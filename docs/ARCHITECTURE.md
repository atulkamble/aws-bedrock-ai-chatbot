# Architecture and application flow

The diagrams describe the existing source code and documented deployment lab, not a verified live AWS environment. Solid arrows show request/data paths; dotted arrows show credential or operational dependencies.

## 1. Logical architecture

```mermaid
flowchart LR
  subgraph Client["Client"]
    U["User"] <--> UI["Browser UI and in-memory history"]
  end
  subgraph App["Application - local or EC2"]
    F["Flask routes"] <--> V["Message validation"]
    F <--> SDK["Boto3 bedrock-runtime"]
    F --> L["Console or systemd journal"]
    I["SSO profile or EC2 role"] -. credentials .-> SDK
  end
  subgraph AWS["AWS managed service"]
    B["Bedrock Runtime Converse API"] <--> M["Selected model - Nova Micro by default"]
  end
  UI <-->|HTTP JSON| F
  SDK <-->|HTTPS signed request| B
```

## 2. Local deployment

```mermaid
flowchart LR
  subgraph Laptop["Developer machine - macOS Linux Windows"]
    W["Browser"] <-->|HTTP localhost 5000| F["Flask development server"]
    F <--> S["Boto3 SDK"]
    P["AWS CLI SSO profile"] -. temporary credentials .-> S
    E["Environment variables"] -. region model token limit .-> F
    F --> L["Terminal logs"]
  end
  S <-->|Signed HTTPS 443| B["Amazon Bedrock Runtime"]
  B <--> M["Selected foundation model"]
```

AWS CLI authentication is a setup step; it is not a proxy for inference. The browser never receives AWS credentials. The Flask server binds to 127.0.0.1:5000.

## 3. EC2 deployment architecture - training lab

```mermaid
flowchart TB
  U["Browser - approved client IP"]
  subgraph Region["AWS Region - us-east-1 example"]
    subgraph VPC["VPC"]
      IGW["Internet gateway"]
      subgraph Subnet["Public subnet - lab example"]
        SG["Security group - TCP 5000 from approved IP"]
        subgraph EC2["EC2 - Amazon Linux 2023"]
          G["Gunicorn - two workers"]
          F["Flask app"]
          S["Boto3 SDK"]
          J["systemd journal"]
          G <--> F
          F <--> S
          F --> J
        end
      end
    end
    I["EC2 instance profile and IAM role"] -. temporary credentials .-> S
    B["Regional Bedrock Runtime endpoint"] <--> M["Nova Micro or configured model"]
  end
  U <-->|HTTP 5000 - lab only| IGW
  IGW <--> SG
  SG <--> G
  S <-->|Outbound HTTPS via internet gateway| IGW
  IGW <-->|HTTPS 443| B
```

The public-subnet example requires a public IPv4 address and a route to an internet gateway, plus outbound HTTPS connectivity. Bedrock is an AWS-managed service outside the customer VPC. No VPC endpoint, NAT gateway, load balancer or CloudWatch log agent is provisioned by the repository. Restrict inbound port 5000 to your IP. For production, use private application hosts, authenticated HTTPS ingress and suitable egress or a Bedrock Runtime interface endpoint.

## 4. End-to-end request sequence

```mermaid
sequenceDiagram
  actor U as User
  participant W as Browser
  participant F as Flask
  participant S as Boto3 SDK
  participant B as Bedrock Runtime
  participant M as Foundation model
  U->>W: Open chatbot
  W->>F: GET /
  F-->>W: HTML CSS JavaScript
  U->>W: Enter prompt
  W->>F: POST /chat with recent history
  F->>F: Validate and normalize messages
  alt Invalid request
    F-->>W: HTTP 400 or 413
    W-->>U: Display error
  else Valid request
    F->>S: Converse with system prompt and token limit
    S->>B: Signed HTTPS request
    alt Inference succeeds
      B->>M: Generate response
      M-->>B: Generated text
      B-->>S: Output, usage, stop reason
      S-->>F: Response object
      F-->>W: HTTP 200 JSON
      W->>W: Update history and render textContent
      W-->>U: Display answer and token count
    else SDK or AWS error
      B-->>S: Error (or SDK fails locally)
      S-->>F: ClientError or BotoCoreError
      F->>F: Log exception
      F-->>W: HTTP 502 with generic error
      W-->>U: Display failure
    end
  end
```

The SDK may fail before a request reaches AWS, for example if credentials are missing. The health route returns a local status only and does not invoke a model.

## 5. Application decision flow

```mermaid
flowchart TD
  A["User submits prompt"] --> B["Trim prompt and include last 10 history messages"]
  B --> C["POST /chat"]
  C --> D{"Body exceeds 128 KiB?"}
  D -->|Yes| E["HTTP 413"]
  D -->|No| F{"Valid JSON and message sequence?"}
  F -->|No| G["HTTP 400"]
  F -->|Yes| H["Normalize roles and text"]
  H --> I["Call Converse with system prompt"]
  I --> J{"SDK call succeeds?"}
  J -->|No| K["Log exception and return HTTP 502"]
  J -->|Yes| L["Extract text usage and stop reason"]
  L --> M["HTTP 200 JSON"]
  M --> N["Render answer and update browser history"]
  E --> O["Display error"]
  G --> O
  K --> O
  N --> P["Enable input for next prompt"]
  O --> P
```

## 6. IAM and credential flow

```mermaid
flowchart LR
  A["Local AWS SSO profile"] --> C["Boto3 credential provider chain"]
  B["EC2 instance profile"] --> C
  C --> D["Temporary AWS credentials"]
  D --> E["SigV4 signed Converse request"]
  E --> F{"AWS authorization"}
  P["IAM policy and applicable organization restrictions"] -.-> F
  F -->|Allowed| G["Model inference"]
  F -->|Denied| H["AccessDeniedException"]
```

Local and EC2 credential sources are alternatives, not simultaneous requirements. Converse requires bedrock:InvokeModel. The example policy scopes access to Nova Micro in us-east-1; different models or inference profiles may require additional resource permissions.

## 7. Components and configuration

| Component | Responsibility |
| --- | --- |
| templates/index.html | Browser UI, recent history, safe text rendering |
| app.py | Flask routes, validation, model invocation and errors |
| Boto3 / Botocore | Credential resolution, signed HTTPS requests, adaptive retries |
| Amazon Bedrock Runtime | Managed model inference through Converse |
| IAM | Authorizes model invocation |
| scripts/ec2-user-data.sh | Installs app and starts Gunicorn via systemd |
| systemd journal | EC2 application diagnostics |

| Setting | Default |
| --- | --- |
| AWS_REGION | us-east-1 |
| BEDROCK_MODEL_ID | amazon.nova-micro-v1:0 |
| MAX_OUTPUT_TOKENS | 512 |
| Temperature | 0.5 |
| Request body limit | 128 KiB |
| Conversation request | 1–11 alternating messages, each 1–8000 characters |
| SDK timeouts | 10 seconds connect, 120 seconds read |

## 8. API contract

- GET / serves the browser UI.
- GET /health returns {"status":"ok"} without calling Bedrock.
- POST /chat accepts {"messages":[{"role":"user","text":"Explain S3"}]}.
- HTTP 200 returns response, model, usage and stopReason.
- HTTP 400 indicates invalid input, 413 an oversized request, and 502 a caught AWS SDK error.

## 9. Scope and future architecture

Browser history is held in JavaScript memory, not a database. The latest five completed turns plus the new prompt are sent to Flask. Refreshing the page or starting a new chat resets history. No authentication, persistence, streaming, RAG, Guardrails, AgentCore or CloudWatch log shipping is implemented. See [ROADMAP.md](ROADMAP.md) for proposed extensions.

References: [Converse API](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_runtime_Converse.html), [Bedrock security](https://docs.aws.amazon.com/bedrock/latest/userguide/security.html), [EC2 deployment guide](EC2_DEPLOYMENT.md).
