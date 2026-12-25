# Amazon Bedrock AI Chatbot

[![License: Non-Commercial Educational Use](https://img.shields.io/badge/License-Non--Commercial%20Educational%20Use-blue)](LICENSE)

**Copyright © 2026 Atul Kamble. Commercial use requires prior written permission.**

**Project author:** [Atul Kamble](https://atulkamble.com/) · [LinkedIn](https://www.linkedin.com/in/atuljkamble/) · [GitHub](https://github.com/atulkamble)

A hands-on cloud and Generative AI project for an illustrative IT training client. Python Flask, Amazon Bedrock Converse and an optional Amazon EC2 deployment.

> Delivery status: source and deployment instructions provided; live AWS deployment and client acceptance remain unverified. This is a restricted training lab, not a production service.

## Delivery navigation

```mermaid
flowchart TD
  A["Client requirements"] --> B["Objectives and scope"]
  B --> C["Technical design"]
  C --> D["AWS and IAM setup"]
  D --> E["Local implementation and testing"]
  E --> F["EC2 deployment"]
  F --> G["Security and acceptance checks"]
  G --> H["Demonstration and handover"]
  H --> I["Cleanup and future scope"]
```

Requirements → objectives → scope → design → implementation → testing → deployment → handover → cleanup → future scope.

## Client requirements and business scenario

```mermaid
flowchart LR
  A["Students and technical professionals"] --> B["Technical questions"]
  B --> C["AI learning assistant"]
  C --> D["Explanations and follow-up answers"]
  C --> E["Model and token usage"]
  D --> F["Expected benefit: accessible learning support"]
```

**Illustrative client:** An IT training organization needs a cloud-based AI assistant for students and technical professionals learning AWS, Azure, DevOps, Linux and programming. This is a hypothetical training scenario, not a commissioned client engagement.

**Business problem:** Repeated technical questions consume instructor time, and learners need a convenient way to obtain explanations and ask follow-up questions.

| ID | Client requirement | Delivery status |
|---|---|---|
| FR-01 | Responsive browser-based chat interface | Implemented in source |
| FR-02 | Generate technical answers using managed AI inference | Bedrock integration implemented; live access unverified |
| FR-03 | Maintain recent conversational context and reset chat | Implemented in browser memory |
| FR-04 | Display model identity and token usage | Implemented in UI |
| FR-05 | Validate requests and provide meaningful failure feedback | Implemented in source |
| NFR-01 | Avoid embedded AWS credentials and scope model access | IAM example and SDK credential chain provided |
| NFR-02 | Limit output tokens and document inference costs | Configurable token cap; hard budget enforcement not implemented |
| NFR-03 | Support local development and repeatable EC2 deployment | Setup guide and user-data script provided; deployment unverified |
| NFR-04 | Provide health checks and operational diagnostics | Health endpoint and terminal/systemd logging provided |
| NFR-05 | Secure public access with authentication, HTTPS and throttling | Future production requirement |

## Project objectives

- Build an accessible technical learning assistant using a managed foundation model rather than training a model from scratch.
- Integrate the Flask backend with Amazon Bedrock Runtime using Boto3 Converse.
- Preserve recent conversation context without requiring a database.
- Use temporary credentials and a least-privilege IAM policy for model invocation.
- Provide repeatable local setup and an Amazon Linux 2023 EC2 deployment lab.
- Validate input, handle service failures, expose a health endpoint and display token usage.
- Document operational cost, security limitations and a path toward production readiness.

### Objective-to-acceptance traceability

| Objective | Requirement IDs | Acceptance evidence |
|---|---|---|
| Deliver responsive AI chat | FR-01, FR-02 | AC-01, AC-03 |
| Preserve recent context and reset | FR-03 | AC-04, AC-05 |
| Report model and token usage | FR-04, NFR-02 | AC-03; review configured token cap |
| Validate input and handle failures | FR-05 | AC-06, AC-07 |
| Secure AWS access | NFR-01 | AC-09 |
| Support deployment and diagnostics | NFR-03, NFR-04 | AC-02, AC-08 |
| Prepare for secure public access | NFR-05 | Future production acceptance; not part of lab |

## Features


### Formatted AI responses (Markdown)

Model replies now render GitHub-Flavored Markdown (GFM), including headings, bold/italic text, nested lists, fenced code, tables, links, and blockquotes, rather than exposing raw `###` and `**` markers. Only assistant replies are rendered as Markdown; user input and errors remain plain text. Generated HTML is sanitized with DOMPurify before insertion, and raw model HTML is ignored. The original reply text remains the source for copy and chat context.

**Browser dependency:** The frontend loads Marked and DOMPurify from jsDelivr CDN. If those scripts cannot load (e.g., offline or blocked by browser/network settings), responses safely fall back to plain text. For fully offline/production usage, vendor reviewed and pinned copies of these libraries locally and apply an appropriate Content Security Policy.

After pulling the latest changes, restart Flask and hard-refresh the browser (`Cmd+Shift+R` on macOS):

```bash
git pull origin main
bash scripts/run-local.sh
```

### Modern chat workspace

| UI feature | Behavior |
|---|---|
| Responsive layout | Desktop sidebar and compact mobile workspace |
| Theme switch | Light and dark modes for the current page |
| Suggested prompts | Cloud, DevOps, Linux and AI learning shortcuts |
| Message composer | Multiline input, character count, Enter to send and Shift+Enter for newline |
| Response controls | Thinking indicator, copy response where clipboard access is supported, retry failed prompt |
| Session details | Last response model and token count; new conversation reset |
| Privacy | In-memory history, safe plain-text rendering, no browser AWS credentials |

The interface uses native HTML, CSS and JavaScript without additional frontend dependencies. Clipboard access depends on browser security context. Browser rendering and live inference must be verified during acceptance testing.
- ChatGPT-style responsive dark UI
- Real Amazon Bedrock `Converse` API integration
- Browser-managed multi-turn chat history
- Explicit `maxTokens` limit; adaptive retry configuration
- Input validation, safe DOM rendering and a health endpoint
- No embedded AWS credentials
- IAM least-privilege example and EC2 user-data deployment
- Local macOS/Windows setup and mocked offline unit tests

**Out of scope:** public authentication, HTTPS, persistent storage, RAG, streaming, automated infrastructure provisioning and hard spending limits.

## Project screenshots — demonstration mockups

These SVG illustrations reproduce the intended interface layout for documentation. They are not browser captures or evidence of successful AWS inference. Sample response and token values are illustrative.

| Screen | Description |
|---|---|
| Dark welcome | Desktop layout and suggested prompts |
| Light welcome | Alternative theme |
| Chat and token usage | Sample conversation and session metadata |
| Mobile | Compact responsive layout |

### Dark mode
![Illustrative dark welcome](docs/screenshots/01-welcome-dark.svg)

### Light mode
![Illustrative light welcome](docs/screenshots/02-welcome-light.svg)

### Sample conversation and token usage
![Illustrative chat](docs/screenshots/03-chat-and-token-usage.svg)

### Mobile layout
<img src="docs/screenshots/04-mobile-layout.svg" alt="Illustrative mobile layout" width="390">

Actual AWS Console screenshots and browser captures should be collected during acceptance testing; no cloud resource state is represented by these mockups.

## Technical stack

| Layer | Technology | Purpose |
|---|---|---|
| Frontend | HTML5, CSS3, JavaScript | Responsive chat UI and in-memory conversation |
| Backend | Python 3.10+, Flask 3.x | HTTP routes, input validation and JSON responses |
| AWS SDK | Boto3, Botocore | Signed AWS API calls, credential resolution and retries |
| Generative AI | Amazon Bedrock Runtime, Converse API | Managed text generation |
| Default model | Amazon Nova Micro | Example model; confirm account and regional availability |
| Compute | Amazon EC2, Amazon Linux 2023 | Optional cloud deployment lab |
| Application server | Gunicorn, systemd | EC2 process hosting and restart management |
| Security | AWS IAM, SSO, EC2 instance profile, security groups | AWS authorization and restricted lab access |
| Networking | VPC, public subnet, internet gateway | Documented EC2 lab topology; manually configured |
| Testing | Python unittest and mocks, curl, PowerShell | Offline tests and endpoint checks |
| Operations | AWS CLI v2, terminal logs, systemd journal | Configuration and diagnostics |
| Version control | Git, GitHub, Markdown, Mermaid | Source management and architecture documentation |

## Architecture

The following diagrams describe the source implementation and proposed restricted EC2 lab, not a verified live deployment.

### Logical system architecture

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

### End-to-end chat request and response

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

### Application decision and error flow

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

### IAM authentication and authorization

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

The local SSO profile and EC2 instance role are alternative credential sources. The browser never receives AWS credentials. See [detailed architecture and configuration](docs/ARCHITECTURE.md).

### Runtime configuration and limits

| Setting | Default or limit | Purpose |
|---|---|---|
| `AWS_REGION` | `us-east-1` | Bedrock Runtime region |
| `BEDROCK_MODEL_ID` | `amazon.nova-micro-v1:0` | Selected model or compatible inference profile |
| `MAX_OUTPUT_TOKENS` | 512 | Maximum generated tokens per request |
| Temperature | 0.5 | Generation variability |
| Request body | 128 KiB | Maximum HTTP request size |
| Conversation | 1–11 alternating messages | Recent context, ending with user |
| Message length | 1–8000 characters | Input validation |
| SDK connect / read timeout | 10 / 120 seconds | Network timeout configuration |

### API contract

| Method | Endpoint | Purpose | Success response |
|---|---|---|---|
| GET | `/` | Serve browser UI | 200 HTML |
| GET | `/health` | Flask liveness only | 200 JSON status ok |
| POST | `/chat` | Invoke Bedrock with conversation | 200 JSON response, model, usage, stopReason |

| HTTP status | Meaning | Action |
|---|---|---|
| 400 | Invalid JSON or messages | Correct request |
| 413 | Body exceeds configured limit | Reduce input |
| 502 | Caught AWS SDK failure | Inspect server logs and AWS configuration |

## Project structure
```text
.
├── app.py
├── templates/index.html
├── requirements.txt
├── .env.example
├── .gitignore
├── iam/bedrock-policy.json
├── scripts/ec2-user-data.sh
├── scripts/verify.sh
├── scripts/setup-local.sh
├── scripts/run-local.sh
├── scripts/test-bedrock.sh
├── scripts/test-api.sh
├── scripts/ec2-diagnostics.sh
├── scripts/ec2-update.sh
├── tests/test_app.py
└── docs/
    ├── ARCHITECTURE.md
    ├── LOCAL_SETUP.md
    ├── EC2_DEPLOYMENT.md
    ├── SECURITY_COST.md
    ├── TROUBLESHOOTING.md
    └── ROADMAP.md
```

## Implementation steps to follow

Follow the phases in order. The existing source is supplied; these steps explain how to reproduce and validate the solution.

| Phase | Implementation activity | Expected outcome |
|---|---|---|
| 1 | Review client requirements, scope and architecture | Agreed lab design and acceptance criteria |
| 2 | Install Git, Python and AWS CLI v2 | Local prerequisites available |
| 3 | Configure SSO or an approved AWS role; verify identity | Valid temporary AWS credentials |
| 4 | Select a supported Bedrock model/profile and grant scoped InvokeModel access | Successful test inference |
| 5 | Clone repository, create virtual environment and install requirements | Local dependencies installed |
| 6 | Review Flask routes, Boto3 configuration and browser UI | Understand end-to-end request flow |
| 7 | Set environment variables and run python app.py | Local UI on 127.0.0.1:5000 |
| 8 | Run mocked unit tests, health and chat checks | Record actual pass/fail results |
| 9 | Configure EC2 networking and IAM instance profile; launch with user data | Gunicorn service running on EC2 |
| 10 | Verify restricted browser access, service logs and token usage | Demonstrate working cloud lab |
| 11 | Review billing, document findings and terminate temporary resources | Avoid unnecessary ongoing charges |

Detailed procedures: [Local setup](docs/LOCAL_SETUP.md), [Architecture](docs/ARCHITECTURE.md), [EC2 deployment](docs/EC2_DEPLOYMENT.md), [Security and cost](docs/SECURITY_COST.md), [Troubleshooting](docs/TROUBLESHOOTING.md).

### Prerequisites checklist

| Prerequisite | Verification | Required for |
|---|---|---|
| Git | `git --version` | Clone repository |
| Python 3.10+ | `python3 --version` or `py -3 --version` | Local application |
| AWS CLI v2 | `aws --version` | AWS setup and diagnostics |
| Approved AWS identity | `aws sts get-caller-identity` | Live inference |
| Supported model and IAM access | Successful Converse test | Live chat |
| EC2 launch and role permissions | Administrator approval | Optional EC2 lab |

### Step 1 — Prepare AWS and verify model access

```mermaid
flowchart TD
  A["Configure approved AWS profile"] --> B["Verify AWS identity"]
  B --> C["Select region and supported model"]
  C --> D["Check scoped InvokeModel permission"]
  D --> E["Test Converse from CLI"]
  E --> F{"Inference successful?"}
  F -->|Yes| G["Continue to local setup"]
  F -->|No| H["Check credentials model and policies"]
  H --> D
```

Follow [local setup](docs/LOCAL_SETUP.md) for prerequisites and SSO. The following example assumes an authorized profile named bedrock-lab.

```bash
aws sso login --profile bedrock-lab
aws sts get-caller-identity --profile bedrock-lab
aws bedrock list-foundation-models --region us-east-1 --profile bedrock-lab
aws bedrock-runtime converse --region us-east-1 --profile bedrock-lab \
  --model-id amazon.nova-micro-v1:0 \
  --messages '[{"role":"user","content":[{"text":"Explain AWS S3"}]}]' \
  --inference-config '{"maxTokens":512}'
```

Catalog discovery requires separate read permissions. The supplied [IAM policy](iam/bedrock-policy.json) grants inference only. Successful inference incurs charges. Verify model availability before continuing.

### Step 2 — Install and run locally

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

The Flask development server listens on localhost only; outbound inference uses signed HTTPS.

```bash
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git
cd aws-bedrock-ai-chatbot
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
export AWS_PROFILE=bedrock-lab AWS_REGION=us-east-1
export BEDROCK_MODEL_ID=amazon.nova-micro-v1:0 MAX_OUTPUT_TOKENS=512
python app.py
```

Open http://127.0.0.1:5000/. For Windows PowerShell and repeat runs, see [local setup](docs/LOCAL_SETUP.md). The app does not automatically load .env.

### Step 3 — Test locally before deploying

```mermaid
flowchart TD
  A["Install dependencies"] --> B["Run mocked unit tests"]
  B --> C{"Tests pass?"}
  C -->|No| D["Fix issue and rerun"]
  D --> B
  C -->|Yes| E["Start Flask and check health"]
  E --> F["Test live chat and follow-up"]
  F --> G{"Acceptance checks pass?"}
  G -->|No| H["Inspect logs and configuration"]
  H --> E
  G -->|Yes| I["Proceed to EC2 lab"]
```

In a second terminal with the virtual environment active:

```bash
python -m unittest discover -s tests -v
curl -fsS http://127.0.0.1:5000/health
curl -fsS -X POST http://127.0.0.1:5000/chat \
  -H 'Content-Type: application/json' \
  -d '{"messages":[{"role":"user","text":"What is Amazon VPC?"}]}'
```

Mocked tests do not invoke AWS. The health endpoint checks Flask only; the chat request tests actual inference and may incur charges.

### Step 4 — Deploy on EC2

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

The lab uses a public IPv4 address, internet gateway route, restricted inbound TCP 5000 and outbound HTTPS. Bedrock is outside the customer VPC. No public production access is recommended.

```mermaid
flowchart TD
  A["Create EC2 role and scoped policy"] --> B["Configure VPC subnet and security group"]
  B --> C["Launch Amazon Linux 2023 with user data"]
  C --> D["Install Python Git and dependencies"]
  D --> E["Clone repository and create virtual environment"]
  E --> F["Enable Gunicorn systemd service"]
  F --> G["Check cloud-init and service logs"]
  G --> H["Verify health and live chat"]
```

Follow [EC2 deployment](docs/EC2_DEPLOYMENT.md). Create the scoped instance role, configure networking, launch Amazon Linux 2023 using [user data](scripts/ec2-user-data.sh), then verify service status and chat. Do not expose the unauthenticated application to the public internet.

### EC2 lab configuration

| Resource | Example setting | Notes |
|---|---|---|
| Region | us-east-1 | Match model and IAM policy |
| AMI | Amazon Linux 2023 | Use supplied user data |
| Instance type | t3.micro example | Confirm capacity and pricing |
| Subnet | Public with internet gateway route | Public IPv4 and DNS required for this example |
| Inbound TCP 5000 | Approved client IP only | Restricted HTTP demo |
| Inbound TCP 22 | Approved IP only, if SSH used | Optional; SSM has separate prerequisites |
| Outbound TCP 443 | Required service connectivity | Packages, GitHub, Bedrock |
| Instance profile | Scoped Bedrock invocation role | No static access keys |
| Service | bedrock-app | Gunicorn via systemd |

### Step 5 — Operational review

```mermaid
flowchart LR
  A["Chat request"] --> B["Input validation and output token cap"]
  B --> C["Bedrock inference"]
  C --> D["Token usage returned to UI"]
  C --> E["AWS billing records"]
  E --> F["Review costs and optional budget alerts"]
  B --> G["Application logs on failure"]
```

Budget alerts are optional configuration, not an implemented hard spending limit.

Use [troubleshooting](docs/TROUBLESHOOTING.md) and [security and cost controls](docs/SECURITY_COST.md). Record actual results, review token usage and AWS charges.

### Security and cost controls

| Risk or cost driver | Current control or recommended action | Status |
|---|---|---|
| Credential exposure | SSO or instance profile; no keys in code | Design provided |
| Unauthorized model access | Scoped InvokeModel policy | Example provided |
| Excessive request size | 128 KiB and message limits | Implemented |
| Excessive output tokens | Configurable output cap | Implemented |
| Unauthorized public chat | Restrict security group; add auth and HTTPS for production | Lab restriction / future hardening |
| Bedrock inference charges | Review input/output usage and model pricing | Manual review |
| EC2, EBS and public IPv4 charges | Terminate lab resources and check billing | Manual cleanup |
| Budget overruns | Configure AWS Budgets alerts | Optional; not a hard spending cap |

### Troubleshooting quick reference

| Symptom | Check |
|---|---|
| AccessDeniedException | Identity, region, scoped model/profile policy and organization restrictions |
| Unsupported on-demand throughput | Select supported inference profile and update IAM |
| Missing credentials | Renew SSO or verify EC2 instance profile |
| Health works but chat fails | Inspect Flask or systemd logs; test Bedrock separately |
| EC2 UI inaccessible | Public IP, route, security group and service status |
| User data fails | Inspect cloud-init status and output log |

See [full troubleshooting guide](docs/TROUBLESHOOTING.md).

## Shell script automation

| Script | Execution environment | Purpose |
|---|---|---|
| [setup-local.sh](scripts/setup-local.sh) | macOS/Linux Bash | Virtual environment, dependencies, mocked tests |
| [run-local.sh](scripts/run-local.sh) | macOS/Linux Bash | Verify AWS identity and start Flask |
| [test-bedrock.sh](scripts/test-bedrock.sh) | AWS CLI v2 with approved credentials | Live model invocation |
| [test-api.sh](scripts/test-api.sh) | Bash with curl | Live health and chat requests |
| [ec2-user-data.sh](scripts/ec2-user-data.sh) | EC2 launch user data | First-boot deployment |
| [ec2-diagnostics.sh](scripts/ec2-diagnostics.sh) | EC2 terminal | Service and cloud-init diagnostics |
| [ec2-update.sh](scripts/ec2-update.sh) | EC2 terminal as ec2-user | Fast-forward update, tests, restart and health check |
| [verify.sh](scripts/verify.sh) | Activated Python environment | Offline tests and optional health check |

```mermaid
flowchart TD
 A["Clone repository"] --> B["setup-local.sh"]
 B --> C["Authenticate AWS profile"]
 C --> D["test-bedrock.sh"]
 D --> E["run-local.sh"]
 E --> F["test-api.sh in second terminal"]
 F --> G["EC2 Console launch with user data"]
 G --> H["ec2-diagnostics.sh"]
 H --> I["ec2-update.sh for later releases"]
```

### Local execution — macOS and Linux

```bash
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git
cd aws-bedrock-ai-chatbot
bash scripts/setup-local.sh
# Use an existing approved SSO profile, or configure one first.
aws configure sso --profile bedrock-lab
aws sso login --profile bedrock-lab
export AWS_PROFILE=bedrock-lab
bash scripts/test-bedrock.sh
bash scripts/run-local.sh
```

Open http://127.0.0.1:5000. In a second terminal from the repository:

```bash
bash scripts/test-api.sh
source .venv/bin/activate
bash scripts/verify.sh --health
```

Both live test scripts invoke Bedrock and may incur charges. Windows users should follow [PowerShell instructions](docs/LOCAL_SETUP.md), or use Bash within a configured WSL environment.

### EC2 Console deployment and maintenance

Paste the existing [user data script](scripts/ec2-user-data.sh) into EC2 → Launch instances → Advanced details → User data, with the scoped instance profile and networking described in the console walkthrough. After first boot, connect as ec2-user and run:

```bash
cd /opt/bedrock-app
bash scripts/ec2-diagnostics.sh
bash scripts/test-api.sh
# For a later release, during an approved maintenance window:
git pull --ff-only origin main
bash scripts/ec2-update.sh
```

The initial pull makes the new maintenance script available on older deployments. The update script also pulls main, installs dependencies, runs tests and restarts the service. It is an in-place lab update, not a transactional deployment; no automatic rollback is provided. Back up any local changes before updating. Do not run user data again as an update mechanism.

### Shell script validation

```bash
for script in scripts/*.sh; do bash -n "$script" || exit 1; done
```

The scripts use explicit Bash invocation so executable file permissions are not required. Live AWS access, EC2 execution and browser behavior must be validated in the target environment.

## AWS Management Console — complete hands-on deployment

Use an approved AWS identity with permissions to inspect Bedrock, create IAM policies and roles, pass the EC2 role, launch EC2 and manage lab networking. Do not use root for routine work. Console labels may vary. This walkthrough uses the existing default VPC (or an equivalent public subnet) and us-east-1; it does not require a NAT gateway, custom KMS key or vector database.

```mermaid
flowchart TD
 A["AWS Console: select region"] --> B["Bedrock model catalog and playground"]
 B --> C["IAM: create scoped policy"]
 C --> D["IAM: create EC2 role"]
 D --> E["VPC: verify public subnet and routes"]
 E --> F["EC2: launch with role and user data"]
 F --> G["Verify service and browser chat"]
 G --> H["Review billing and clean up"]
```

### Console step 1 — Verify Amazon Bedrock

1. Sign in to [AWS Console](https://console.aws.amazon.com/).
2. Select **US East (N. Virginia) — us-east-1**.
3. Search for **Amazon Bedrock** and open **Model catalog**.
4. Find **Amazon Nova Micro**; confirm the model ID is `amazon.nova-micro-v1:0` and direct on-demand inference is available in the region.
5. Open the model in the chat/text playground if offered. Set maximum output tokens to 512 where available and enter: Explain Amazon VPC in three sentences.
6. Run the prompt and verify a response. Playground requests may incur charges and can require additional permissions (including streaming invocation). The EC2 policy below is for non-streaming Converse only.

Most serverless models are available automatically subject to IAM and account restrictions; do not assume a legacy model-access request is required. If a different model requires an inference profile, update both the IAM policy and the user-data model setting before launch. See [model access documentation](https://docs.aws.amazon.com/bedrock/latest/userguide/model-access.html).

### Console step 2 — Create the IAM policy

1. Open [IAM](https://console.aws.amazon.com/iam/) → Policies → Create policy.
2. Select JSON and paste the following policy.
3. Choose Next, name it `BedrockNovaMicroInvokePolicy`, review and create.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "InvokeNovaMicro",
      "Effect": "Allow",
      "Action": [
        "bedrock:InvokeModel"
      ],
      "Resource": [
        "arn:aws:bedrock:us-east-1::foundation-model/amazon.nova-micro-v1:0"
      ]
    }
  ]
}
```

### Console step 3 — Create the EC2 IAM role

1. IAM → Roles → Create role.
2. Trusted entity type: AWS service. Use case: EC2.
3. Select the custom policy `BedrockNovaMicroInvokePolicy`.
4. Name the role `BedrockEC2Role`, review and create.
5. Confirm the trust relationship allows `ec2.amazonaws.com` to assume the role. The EC2 role supplies temporary credentials; no access keys are needed.

### Console step 4 — Verify networking

Open [VPC Console](https://console.aws.amazon.com/vpc/) in us-east-1. Select an existing lab VPC and subnet. Check the subnet's associated route table has `0.0.0.0/0` targeting an attached internet gateway. Ensure DNS resolution and public IPv4 assignment are available. If no suitable VPC exists, use VPC → Create VPC → VPC and more, select public subnets only and no NAT gateway for this restricted lab; review the preview and charges before creation.

### Console step 5 — Launch EC2

Open [EC2 Console](https://console.aws.amazon.com/ec2/) → Instances → Launch instances.

| Console field | Lab value |
|---|---|
| Name | bedrock-ai-server |
| AMI | Amazon Linux 2023, x86_64 |
| Instance type | t3.micro example; verify pricing and capacity |
| Key pair | Existing or new key pair for SSH; store private key securely |
| VPC and subnet | Verified public subnet |
| Auto-assign public IP | Enable |
| Security group | bedrock-chat-sg |
| Inbound custom TCP 5000 | My IP only |
| Inbound SSH 22 | My IP only, if SSH is used |
| Outbound | Allow HTTPS and required DNS/network connectivity |
| Storage | Default encrypted root volume; verify delete on termination |
| Advanced details → IAM instance profile | BedrockEC2Role |
| Metadata options | Require IMDSv2 |
| Advanced details → User data | Paste the script below as plain text |

Do not use Anywhere (0.0.0.0/0) for inbound 5000 or SSH. If using Session Manager instead of SSH, configure its separate instance permissions and connectivity first.

```bash
#!/bin/bash
set -euxo pipefail
dnf install -y python3 python3-pip git
id ec2-user
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git /opt/bedrock-app
cd /opt/bedrock-app
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
chown -R ec2-user:ec2-user /opt/bedrock-app
cat > /etc/systemd/system/bedrock-app.service <<'EOF'
[Unit]
Description=Amazon Bedrock AI Chatbot
Wants=network-online.target
After=network-online.target
[Service]
User=ec2-user
WorkingDirectory=/opt/bedrock-app
Environment=AWS_REGION=us-east-1
Environment=BEDROCK_MODEL_ID=amazon.nova-micro-v1:0
ExecStart=/opt/bedrock-app/.venv/bin/gunicorn --workers 2 --timeout 120 --bind 0.0.0.0:5000 app:app
Restart=on-failure
RestartSec=5
NoNewPrivileges=true
ProtectSystem=full
ProtectHome=true
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now bedrock-app
```

Review the configuration and estimated charges, then select Launch instance. Wait for running state and passing status checks. User data runs on first boot by default and may take several minutes.

### Console step 6 — Verify deployment

EC2 → Instances → select bedrock-ai-server → Connect. Use the SSH client tab with the selected key pair, or Session Manager if configured. Run these commands in the instance terminal:

```bash
sudo cloud-init status --wait
sudo tail -100 /var/log/cloud-init-output.log
sudo systemctl status bedrock-app --no-pager
sudo journalctl -u bedrock-app -n 80 --no-pager
curl -fsS http://127.0.0.1:5000/health
```

Expected health response: `{"status":"ok"}`. This does not prove model access.

Copy the public IPv4 address from EC2 instance details and open `http://PUBLIC_IPV4:5000` from the approved client IP. This is plain HTTP for a restricted training demo only; do not enter sensitive data.

| Test | Expected result |
|---|---|
| Open browser | Modern Bedrock AI workspace |
| Ask Explain AWS S3 | AI-generated response |
| Ask a follow-up | Recent context used |
| Switch theme | Light/dark interface |
| New conversation | History cleared |
| Check session details | Model ID and token usage |

If chat fails, inspect the service logs, role attachment, model availability and outbound connectivity. See [troubleshooting](docs/TROUBLESHOOTING.md).

### Console step 7 — Review cost and clean up

1. Open Billing and Cost Management → Budgets → Create budget. Configure a cost budget and alert threshold appropriate for your account; alerts do not enforce a hard spending limit.
2. Review Cost Explorer for Bedrock, EC2, EBS and public IPv4 charges (billing data can lag).
3. After collecting demo evidence, EC2 → Instances → select the lab instance → Instance state → Terminate instance.
4. Check Volumes and Elastic IPs; remove only unused lab resources. Delete the lab security group, role and policy if no longer used. Remove a dedicated lab VPC only if created for this exercise and empty.
5. Recheck billing. Do not delete shared or unrelated resources.

The console creates the infrastructure; the included shell user data installs the application automatically. No local AWS CLI is required for this EC2 walkthrough, although instance-terminal commands are used for diagnostics. No resources are created merely by following this documentation in GitHub.

## Project costing and budget management

Planning estimate dated 25 December 2026, USD, us-east-1, Linux on-demand, no credits or discounts assumed. INR examples use a **planning exchange rate of ₹90/USD**, not a live FX quote. Taxes, exchange fees, labor, existing laptop/internet and unrelated account resources are excluded. Verify rates in AWS Pricing Calculator before launch.

### AWS unit costs

| Resource | Assumed rate | Billing basis |
|---|---:|---|
| EC2 t3.micro | $0.0104 | Running hour |
| EBS gp3, baseline performance | $0.08 | GB-month |
| Public IPv4 | $0.005 | Address-hour |
| Nova Micro input | $0.035 | Million tokens |
| Nova Micro output | $0.14 | Million tokens |
| IAM, VPC, subnet, route table, security group, internet gateway | $0 direct resource charge | Other usage may be billed |
| GitHub public repository and open-source stack | $0 assumed | No paid add-ons |

### Workload assumptions and scenarios

Assume 1,000 input tokens per request including system prompt and recent history, and 300 output tokens on average. The configured output cap is 512, not a guaranteed average. Model cost per request = (1,000 × 0.035 + 300 × 0.14) / 1,000,000 = $0.000077. EC2 uses an 8 GB gp3 root volume; monthly estimate uses 730 hours. Short lab assumes volume and public IP are released after four hours; actual EBS proration follows billing month length.

| Cost item | Local: 1,000 requests | 4-hour lab: 100 requests | Monthly: 80 running hours, 1,000 requests | Monthly: 730 hours, 10,000 requests |
|---|---:|---:|---:|---:|
| EC2 | $0 | $0.0416 | $0.832 | $7.592 |
| EBS | $0 | $0.0035 | $0.64 | $0.64 |
| Public IPv4 | $0 | $0.0200 | $0.40 | $3.65 |
| Bedrock | $0.077 | $0.0077 | $0.077 | $0.77 |
| **Estimated subtotal** | **$0.08** | **$0.07** | **$1.95** | **$12.65** |
| Approximate INR (unrounded subtotal) | ₹7 | ₹7 | ₹175 | ₹1,139 |
| Suggested monthly account budget for isolated lab | $1 | $1 | $5 | $20 |

For the 80-hour scenario, EBS remains provisioned all month and the automatically assigned public IPv4 is released when stopped; retained Elastic IPs may still be billed. Subtotals exclude data transfer, excess T3 CPU credits, snapshots, extra storage performance, optional logging, taxes and budget add-ons. The four-hour estimate is not a minimum invoice or free-tier guarantee. A t3.micro is a training example, not a validated capacity recommendation.

### Token usage sensitivity

| Requests | Input tokens | Output tokens | Estimated model cost |
|---:|---:|---:|---:|
| 100 | 100,000 | 30,000 | $0.0077 |
| 1,000 | 1,000,000 | 300,000 | $0.077 |
| 10,000 | 10,000,000 | 3,000,000 | $0.77 |
| 100,000 | 100,000,000 | 30,000,000 | $7.70 |

### AWS Console budget configuration

1. Open Billing and Cost Management → Budgets → Create budget.
2. Choose Customize (advanced) → Cost budget, monthly recurring.
3. Name it bedrock-ai-lab-monthly and choose $5 for scheduled labs or $20 for always-on demos. Review scope and cost filters; an account-wide budget includes unrelated resources.
4. Configure actual spend alerts at 50%, 80% and 100%, and forecasted spend at 100% if available. Enter your own email address.
5. Review and create. Verify alert recipients and review Cost Explorer by service and region. Billing data and alerts can be delayed.
6. Budget alerts do not stop resources or cap charges. Review AWS Budgets pricing before enabling optional budget actions.

```mermaid
flowchart LR
 A["EC2 hours and storage"] --> D["AWS billing"]
 B["Public IPv4 hours"] --> D
 C["Bedrock input and output tokens"] --> D
 D --> E["Cost Explorer and AWS Budgets"]
 E --> F["50%, 80%, 100% alerts"]
 F --> G["Operator reviews usage and stops or terminates lab"]
```

### Cost optimization and project budget scope

- Prefer local execution for development; use EC2 only for cloud demonstrations.
- Keep the low-cost model and explicit output cap; shorten conversation context if usage grows.
- Stop EC2 between sessions, or terminate disposable instances and verify root volume deletion. Check retained volumes, snapshots and Elastic IPs.
- Avoid NAT gateways, load balancers, databases, provisioned throughput and paid logging for this restricted lab. Future production architecture requires a separate estimate.
- Track actual input/output token counts, instance hours and invoice line items; reconcile estimates after the practical.
- Development and training labor are not included. A client quotation should separately budget implementation hours × agreed rate, testing, handover, support and applicable taxes.

Pricing references: [Bedrock pricing](https://aws.amazon.com/bedrock/pricing/), [AWS Nova cost example](https://aws.amazon.com/tw/blogs/machine-learning/effective-cost-optimization-strategies-for-amazon-bedrock/), [Nova Micro rate reference](https://compute.info/seller/aws/nova-micro/), [EC2 on-demand pricing](https://aws.amazon.com/ec2/pricing/on-demand/), [EC2 rate reference](https://instances.usage.ai/aws/ec2/t3.micro/), [EBS pricing](https://aws.amazon.com/ebs/pricing/), [VPC pricing](https://aws.amazon.com/vpc/pricing/), [AWS Budgets](https://aws.amazon.com/aws-cost-management/aws-budgets/), [AWS Pricing Calculator](https://calculator.aws/).

## Acceptance criteria and expected deliverables

| Test | Expected result | Evidence to collect |
|---|---|---|
| AC-01 Open application | Browser chat interface loads | Screenshot or HTTP 200 |
| AC-02 Health check | GET /health returns status ok | HTTP response |
| AC-03 Submit technical question | Model-generated answer, model ID and usage | Chat response and token count |
| AC-04 Ask follow-up | Recent conversation context is included | Two-turn demonstration |
| AC-05 Reset chat | Browser conversation is cleared | UI demonstration |
| AC-06 Invalid input | HTTP 400; oversized request returns 413 | API test output |
| AC-07 AWS SDK failure | Generic HTTP 502 and server-side exception log | Mocked failure test |
| AC-08 EC2 deployment | Service starts and approved client can access it | systemctl status and health response |
| AC-09 Security review | No committed AWS secrets; scoped role and restricted inbound access | Configuration review |
| AC-10 Cleanup | Temporary lab resources removed | AWS resource and billing review |

Deliverables: source code, architecture diagrams, local and EC2 setup guides, IAM policy example, deployment script, test suite and learner-recorded validation evidence. These are target acceptance criteria, not claims of completed live tests.

## Client demonstration and handover

```mermaid
flowchart TD
  A["Demonstrate architecture and chatbot"] --> B["Collect test and deployment evidence"]
  B --> C{"Agreed acceptance criteria met?"}
  C -->|No| D["Record issues and remediate"]
  D --> B
  C -->|Yes| E["Share source guides and limitations"]
  E --> F["Request client acceptance"]
  F --> G["Handover or terminate lab resources"]
```

Demonstrate the architecture, local UI, a technical question and follow-up, token usage, reset, invalid input, offline test results and restricted EC2 access. Record each acceptance criterion as Pass, Fail or Not run, with evidence and any outstanding issue. Share the repository revision, setup guides, IAM policy, deployment script, operating instructions and known limitations. Obtain client approval only after agreed criteria are verified; no approval is implied by this sample.

### Handover package

| Deliverable | Location or evidence | Status |
|---|---|---|
| Application source | app.py and templates/ | Provided |
| Architecture | README and docs/ARCHITECTURE.md | Provided |
| Installation and deployment | docs/LOCAL_SETUP.md and docs/EC2_DEPLOYMENT.md | Provided |
| IAM and automation | iam/ and scripts/ | Provided |
| Test suite | tests/ | Provided; execution not verified |
| Live inference and EC2 evidence | Learner or operator test record | Pending |
| Client acceptance | Agreed sign-off record | Pending |

## Cleanup

After demonstration, terminate lab-only EC2 resources, check EBS and public IP charges, remove unused lab IAM artifacts and review billing. Do not remove unrelated resources. See [cleanup guidance](docs/SECURITY_COST.md).

### Cleanup checklist

| Resource | Action | Evidence |
|---|---|---|
| Lab EC2 instance | Terminate when no longer needed | Instance state |
| EBS volumes | Check and remove unused lab volumes | Volume inventory |
| Public IP / Elastic IP | Release unused lab allocations if applicable | Address inventory |
| IAM role and policy | Remove only unused lab-specific artifacts | IAM review |
| Billing | Review remaining charges and budget alerts | Billing review |

## Future scope

**Proposed target architecture — not implemented.**

```mermaid
flowchart LR
  U["Authenticated user"] --> A["HTTPS ingress - ALB ACM and WAF"]
  I["Cognito"] -. authentication .-> A
  A --> F["Private application tier"]
  F --> B["Bedrock Runtime"]
  F --> K["Bedrock Knowledge Bases"]
  S["Approved S3 documents"] --> K
  K --> F
  F --> D["DynamoDB chat history"]
  F --> G["CloudWatch monitoring"]
  B -. optional .-> R["Bedrock Guardrails"]
  F -. optional .-> T["AgentCore approved tools"]
  P["GitHub Actions and IaC"] -. deployment .-> F
```

The following enhancements are proposed, not implemented in the current starter.

| Phase | Enhancement | Business benefit |
|---|---|---|
| 2 | Streaming responses, model selection and improved chat UX | Faster perceived responses and flexibility |
| 3 | Amazon S3 and Bedrock Knowledge Bases with citations | Answers grounded in approved training material |
| 4 | DynamoDB conversation persistence and user preferences | Continuity across sessions |
| 5 | Cognito authentication, HTTPS via ALB/ACM, WAF and application rate limits | Secure multi-user access |
| 6 | CloudWatch metrics, logs, alarms and AWS Budgets alerts | Operational visibility and cost awareness |
| 7 | Terraform or CDK and GitHub Actions CI/CD | Repeatable infrastructure and releases |
| 8 | Bedrock Guardrails, evaluation and AgentCore with approved tools | Controlled AI workflows and quality monitoring |
| 9 | Evaluate serverless or container-based deployment | Scalability and operational efficiency |

Production rollout requires security review, load testing, model quality evaluation, data governance, cost controls and explicit client acceptance. See [ROADMAP.md](docs/ROADMAP.md).

## Conclusion

This project demonstrates the design and source implementation of a cloud-native generative AI learning assistant using Python Flask, Amazon Bedrock and AWS IAM, with a documented EC2 deployment path. It connects business requirements to technical architecture, implementation steps and measurable acceptance criteria. The starter is suitable for hands-on cloud and DevOps training; live inference, deployment and test results must be verified in the learner's AWS account before claiming successful delivery. Public production use requires the additional security and operational controls described above.

## Official AWS references

- [Bedrock user guide](https://docs.aws.amazon.com/bedrock/latest/userguide/what-is-bedrock.html)
- [Converse API](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_runtime_Converse.html)
- [Supported models](https://docs.aws.amazon.com/bedrock/latest/userguide/models-supported.html)
- [Bedrock pricing](https://aws.amazon.com/bedrock/pricing/)

## Validation status

Source and documentation reviewed. Live AWS inference, EC2 deployment and actual client acceptance are not verified. Record test execution evidence before marking the project delivered.

## Maintainer and professional links

**Atul Kamble** — Cloud Solutions Architect and Trainer

| Platform | Link |
|---|---|
| Website | [atulkamble.com](https://atulkamble.com/) |
| LinkedIn | [linkedin.com/in/atuljkamble](https://www.linkedin.com/in/atuljkamble/) |
| GitHub | [github.com/atulkamble](https://github.com/atulkamble) |

Connect for cloud architecture, AWS, DevOps and generative AI projects.

## License and commercial use

This source-available project is licensed under the [Non-Commercial Educational Use License](LICENSE), not an OSI-approved open-source license. Personal learning and private non-commercial modifications are permitted; resale, paid training, commercial deployment, client work and unauthorized redistribution are prohibited unless separately authorized in writing. GitHub viewing and forking rights, applicable legal exceptions and third-party licenses remain unaffected.

For commercial licensing, contact the maintainer through [atulkamble.com](https://atulkamble.com/) or [LinkedIn](https://www.linkedin.com/in/atuljkamble/).

## Container package and releases

The planned initial version is v1.0.0. The tag-triggered [release workflow](.github/workflows/release.yml) runs unit tests and shell syntax checks, builds a Docker image, checks its health endpoint, pushes to GHCR and creates a GitHub release. Live inference is not tested by this workflow.

Maintainer publication (authenticated GitHub CLI):

```bash
gh release view v1.0.0 --repo atulkamble/aws-bedrock-ai-chatbot
# If the version does not already exist:
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git
cd aws-bedrock-ai-chatbot
git tag v1.0.0
git push origin v1.0.0
```

Monitor [Actions](https://github.com/atulkamble/aws-bedrock-ai-chatbot/actions). After success, review package visibility in GitHub Packages; new packages may be private. The project license remains applicable.

```bash
docker pull ghcr.io/atulkamble/aws-bedrock-ai-chatbot:v1.0.0
# Local build alternative:
docker build -t bedrock-ai-chatbot:local .
```

To run locally with an existing AWS CLI profile (authenticate first; use a dedicated least-privilege profile):

```bash
docker run --rm -p 127.0.0.1:5000:5000 \
  -e AWS_PROFILE=bedrock-lab -e AWS_REGION=us-east-1 \
  -e AWS_CONFIG_FILE=/aws/config -e AWS_SHARED_CREDENTIALS_FILE=/aws/credentials \
  -e AWS_EC2_METADATA_DISABLED=true \
  -v "$HOME/.aws:/aws:ro" \
  ghcr.io/atulkamble/aws-bedrock-ai-chatbot:v1.0.0
```

The non-root container must have read access to the mounted profile files. SSO cache paths and permissions may require a dedicated credential mount or temporary session credentials; never bake credentials into images. On EC2 use a suitable instance role and container credential configuration instead. Images are built for the hosted runner architecture (amd64); Apple Silicon may need `--platform linux/amd64` or a native local build. See [CHANGELOG.md](CHANGELOG.md) and [Releases](https://github.com/atulkamble/aws-bedrock-ai-chatbot/releases).

## Final step — Delete AWS lab resources (cost cleanup)

After the demonstration, use the [project-specific deletion script](scripts/delete-aws-resources.sh) to terminate the named EC2 lab instance and attempt to delete its dedicated security group. This is **not** a generic account cleanup script. It checks the AWS account, selected region, EC2 instance ID, VPC ID, `Name=bedrock-ai-server` tag and, when present, `BedrockEC2Role` before making changes. It **never deletes** a VPC, subnet, KMS key, account budget, EBS snapshots or unrelated cloud resources.

**Prerequisites:** AWS CLI v2, an approved AWS CLI profile with EC2 read/terminate and security-group permissions, and the exact lab instance ID and VPC ID from EC2 Console. For optional IAM cleanup, also grant appropriately scoped IAM read/delete permissions. Do not run against shared infrastructure.

| Step | Command/action | Outcome |
|---|---|---|
| 1. Confirm the AWS identity | `aws sts get-caller-identity` | Verify account |
| 2. Find the instance and VPC IDs | EC2 → Instances → bedrock-ai-server → Details | Confirm exact IDs |
| 3. Preview | `bash scripts/delete-aws-resources.sh --instance-id i-EXAMPLE --vpc-id vpc-EXAMPLE --profile bedrock-lab` | Read-only checks, no deletion |
| 4. Delete project EC2 resources | Same command with `--apply` | Requires typed confirmation; terminates EC2, attempts lab security-group deletion |
| 5. Optional: also delete IAM | Add `--remove-iam --apply` | Separate IAM confirmation and dependency checks |
| 6. Verify billing and leftovers | EC2 Volumes, Elastic IPs, Snapshots; IAM; Billing/Cost Explorer | Check retained resources and charges |

Replace `i-EXAMPLE` and `vpc-EXAMPLE` with real IDs:

```bash
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git
cd aws-bedrock-ai-chatbot

# Safe read-only preview first
bash scripts/delete-aws-resources.sh \
  --instance-id i-0123456789abcdef0 \
  --vpc-id vpc-0123456789abcdef0 \
  --region us-east-1 --profile bedrock-lab

# Run only after checking the preview (will ask for confirmation)
bash scripts/delete-aws-resources.sh \
  --instance-id i-0123456789abcdef0 \
  --vpc-id vpc-0123456789abcdef0 \
  --region us-east-1 --profile bedrock-lab --apply

# OPTIONAL instead of the previous --apply invocation:
# Add --remove-iam when the role and policy are dedicated to this lab.
```

**Important:** EC2 termination can delete volumes with `DeleteOnTermination=true`, causing irreversible data loss. The script does not find/delete every potentially billable resource, does not undo Bedrock model usage charges, and does not remove the GitHub repository or container package. IAM cleanup is optional; if the IAM role or policy is shared, do not enable it. Resource naming and roles are based on this README's AWS Console deployment walkthrough; installations that use different names or Terraform/CloudFormation require their own teardown steps. If the instance is already terminated, use the console to inspect leftovers rather than bypassing checks.

**Maintainer:** [Atul Kamble](https://atulkamble.com/) · [LinkedIn](https://www.linkedin.com/in/atuljkamble/) · [GitHub](https://github.com/atulkamble)
