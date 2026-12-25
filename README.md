# ☁️ Amazon Bedrock AI Chatbot

A practical **Generative AI chatbot** built using **Amazon Bedrock, Python Flask, Boto3, HTML/CSS/JavaScript, IAM and Amazon EC2**. Designed as a step-by-step AWS training project, with offline unit tests and a documented EC2 lab.

> **Project status:** Starter application code provided. Live Bedrock model access, deployment and cost depend on your AWS account. This repository does not provision AWS infrastructure.

## Features
- ChatGPT-style responsive dark UI
- Real Amazon Bedrock `Converse` API integration
- Browser-managed multi-turn chat history
- Explicit `maxTokens` limit; adaptive retry configuration
- Input validation, safe DOM rendering and a health endpoint
- No embedded AWS credentials
- IAM least-privilege example and EC2 user-data deployment
- Local macOS/Windows setup and mocked offline unit tests

## Architecture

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

### Chat request and response flow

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

See [complete architecture documentation](docs/ARCHITECTURE.md) for local and EC2 deployment, IAM, validation, error handling and configuration.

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
├── tests/test_app.py
└── docs/
    ├── ARCHITECTURE.md
    ├── LOCAL_SETUP.md
    ├── EC2_DEPLOYMENT.md
    ├── SECURITY_COST.md
    ├── TROUBLESHOOTING.md
    └── ROADMAP.md
```

## Run the application (macOS / Linux / Windows)

**Full, tested-against-source instructions:** [docs/LOCAL_SETUP.md](docs/LOCAL_SETUP.md) covers Git, Python virtual environments, AWS SSO profiles, Bedrock model selection, macOS/Linux and Windows PowerShell, chat/health checks, offline tests and troubleshooting.

**Quick start: macOS/Linux** (after setting up AWS CLI SSO profile `bedrock-lab` and verifying Bedrock model access):

```bash
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git
cd aws-bedrock-ai-chatbot
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
export AWS_PROFILE=bedrock-lab
export AWS_REGION=us-east-1
export BEDROCK_MODEL_ID=amazon.nova-micro-v1:0
python app.py
```

Open **http://127.0.0.1:5000/**. Check `http://127.0.0.1:5000/health`; successful AI responses additionally require valid AWS credentials and Bedrock invoke permission. **The current app does not automatically load `.env`**, so set the environment variables in the terminal. Replace the model ID if a different supported model or inference profile is required. See the linked guide for Windows instructions.

## Verify Amazon Bedrock access
```bash
aws --version
aws bedrock list-foundation-models --region us-east-1 --query 'modelSummaries[].modelId'
aws bedrock list-inference-profiles --region us-east-1
aws bedrock-runtime converse --region us-east-1 \
  --model-id amazon.nova-micro-v1:0 \
  --messages '[{"role":"user","content":[{"text":"Explain AWS S3"}]}]' \
  --inference-config '{"maxTokens":512}'
```
Availability varies by account/region; some models require inference profiles. Set `BEDROCK_MODEL_ID` to an actually supported model or inference profile, and update IAM permissions. **These commands incur inference charges when invoked successfully.**

## Run offline tests
```bash
python -m unittest discover -s tests -v
```
Tests mock Bedrock and do not call AWS.

## API
```bash
curl -X POST http://127.0.0.1:5000/chat \
  -H 'Content-Type: application/json' \
  -d '{"messages":[{"role":"user","text":"What is Amazon VPC?"}]}'
```
Health endpoint: `GET /health`.

## Detailed tutorials
1. [Install on macOS / Windows / Linux](docs/LOCAL_SETUP.md)
2. [Architecture and data flow](docs/ARCHITECTURE.md)
3. [Deploy to Amazon EC2 with user data](docs/EC2_DEPLOYMENT.md)
4. [IAM, security and cost controls](docs/SECURITY_COST.md)
5. [Troubleshooting](docs/TROUBLESHOOTING.md)
6. [Advanced project roadmap (RAG, Guardrails, AgentCore)](docs/ROADMAP.md)

## Security warning
This is a **training application**, not a public-production-ready chatbot. It does not include authentication, throttling, HTTPS or billing guardrails. Restrict EC2 port 5000 to your own IP for lab access. Anyone with access to the endpoint can incur Bedrock inference charges. Use EC2 roles or SSO, never commit access keys.

## AWS services
**Implemented:** Amazon Bedrock, IAM role policy, Amazon EC2 deployment example.  
**Optional future:** CloudWatch alarms, S3/Managed Knowledge Bases, DynamoDB, Lambda, API Gateway, Cognito, Bedrock Guardrails, AgentCore.

## Cost and cleanup
Bedrock inference and EC2/EBS are not automatically free. See [security and cost guidance](docs/SECURITY_COST.md) and [Bedrock pricing](https://aws.amazon.com/bedrock/pricing/). Terminate lab resources when finished.

## Maintainer
[Atul Kamble](https://github.com/atulkamble)


---

# Complete hands-on lab manual

All source files are already included in this repository. Follow the sections below in order. Commands assume the repository root unless stated otherwise.

### Local installation: macOS, Linux and Windows

### Prerequisites
- Python 3.10+ and pip
- AWS CLI v2
- An AWS account authorized to invoke an available Amazon Bedrock model
- A configured AWS SSO profile or other short-lived credentials (avoid static credentials)

### Authenticate and verify
```bash
aws --version
aws configure sso
aws sso login --profile your-profile
export AWS_PROFILE=your-profile
aws sts get-caller-identity
aws bedrock list-foundation-models --region us-east-1 --query 'modelSummaries[].modelId'
aws bedrock list-inference-profiles --region us-east-1
```

Choose a model ID that supports Converse and on-demand invocation in your region. For a model requiring an inference profile, use that profile ID and update IAM accordingly. The starter model is `amazon.nova-micro-v1:0`.

### macOS/Linux
```bash
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git
cd aws-bedrock-ai-chatbot
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
export AWS_REGION=us-east-1
export BEDROCK_MODEL_ID=amazon.nova-micro-v1:0
python app.py
```

### Windows PowerShell
```powershell
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git
cd aws-bedrock-ai-chatbot
py -3 -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
$env:AWS_REGION="us-east-1"
$env:BEDROCK_MODEL_ID="amazon.nova-micro-v1:0"
python app.py
```

Visit http://127.0.0.1:5000 and ask a question. Optional health check: `curl http://127.0.0.1:5000/health`.

### Offline tests
```bash
python -m unittest discover -s tests -v
```

### Notes
- The local Flask server is development-only.
- Do not commit credentials or AWS configuration files.
- There is no per-user auth, persistence or streaming in this starter.


### System architecture

See [Architecture and application flow](docs/ARCHITECTURE.md) for the detailed deployment and security diagrams. The EC2 lab uses systemd journal logs; CloudWatch log shipping is not implemented.

### Request path
1. Browser sends chat messages to `POST /chat`.
2. Flask validates message count, roles and lengths; history remains in the browser only.
3. Boto3 calls Bedrock Runtime `converse` with an explicit `maxTokens` limit.
4. The server returns model text and token usage. The browser renders output with `textContent` to prevent HTML injection.

### API contract
`GET /health` returns `{"status":"ok"}`.
`POST /chat` accepts `{"messages":[{"role":"user","text":"Explain S3"}]}`.
A successful response contains `response`, `model`, `usage`, and `stopReason`.
The server requires an alternating user/assistant conversation ending in a user message; at most 11 messages and 8000 characters per message.

### Current scope
No database, S3 upload, retrieval augmentation, agent tools, authentication or persistent chat is included. See [ROADMAP.md](docs/ROADMAP.md) for future phases.


### Amazon Linux 2023 EC2 deployment lab

### 1. Choose region and IAM
Use us-east-1 for this lab. Select a compatible model with the Bedrock model catalog and test it. Create an EC2 IAM role with trust for `ec2.amazonaws.com`; attach the least-privilege policy in [iam/bedrock-policy.json](iam/bedrock-policy.json). This policy is for Nova Micro in us-east-1. An inference profile needs both profile and underlying model resource permissions.

### 2. Create instance
1. Open EC2 → Launch instance.
2. Name it `bedrock-ai-server` and choose Amazon Linux 2023.
3. Choose a small instance size based on current pricing (e.g. t3.micro).
4. Assign the EC2 role above in Advanced details → IAM instance profile.
5. Permit SSH port 22 only from your IP or use Systems Manager Session Manager. For a restricted demo, permit TCP 5000 only from your IP.
6. Paste [scripts/ec2-user-data.sh](scripts/ec2-user-data.sh) into user data.
7. Launch the instance; user data runs only on first boot by default.

### 3. Verify
SSH or connect through Session Manager, then run:
```bash
sudo cloud-init status --wait
sudo tail -100 /var/log/cloud-init-output.log
sudo systemctl status bedrock-app --no-pager
sudo journalctl -u bedrock-app -n 80 --no-pager
curl -fsS http://127.0.0.1:5000/health
```
From your IP, visit `http://INSTANCE_PUBLIC_IP:5000` (lab-only, plain HTTP).

### 4. Production hardening (not implemented by this starter)
Put the application behind HTTPS via an Application Load Balancer and ACM certificate or a properly secured reverse proxy. Add authentication (Cognito or equivalent), application-level authorization, request throttling, WAF, CloudWatch alarms, patching and secrets management. Keep instances private if possible. Restrict IAM permissions and model IDs. Do not expose the demo application openly: anyone with access could generate billable model requests.

### 5. Cleanup
Terminate the instance, verify EBS volumes are removed, release unattached Elastic IPs, and delete temporary IAM artifacts. Review AWS Billing/Cost Explorer. **Never delete unrelated resources.**


### Security and cost checklist

### IAM
The starter IAM policy grants `bedrock:InvokeModel` for one foundation model only. Assign it to the EC2 instance role; do not embed access keys. For inference profiles, grant access to the profile ARN and routed foundation model ARNs as needed. Avoid `bedrock:*` and broad administrator policies.

### Data security
Never submit secrets or sensitive customer content to a public demo. Use HTTPS and authentication before public use; cap message length and implement per-user rate limits. This starter does **not** implement these public-production protections. Bedrock invocation logging, if enabled, can capture prompts and responses, including PII. Configure encrypted logs, access controls and retention.

### Cost control
Bedrock inference is billed according to the selected model, input and output tokens and region. EC2, EBS, networking and CloudWatch may also cost money. Current prices: https://aws.amazon.com/bedrock/pricing/ . Set AWS Budgets alerts, use short demos, cap output tokens, and avoid provisioned throughput for this lab. The app does not create a KMS key, NAT gateway or vector database.

### Cleanup
Terminate any EC2 instance used only for the lab, remove unattached resources and check remaining charges. Stopping an instance does not necessarily eliminate EBS costs.


### Troubleshooting

| Symptom | Check |
| --- | --- |
| `AccessDeniedException` | Verify instance profile or SSO identity, model ARN, regional access and any SCP. An inference profile needs additional resource ARNs. |
| `ValidationException: on-demand throughput isn't supported` | Use a supported inference profile ID from `aws bedrock list-inference-profiles`. |
| `ResourceNotFoundException` | Verify actual model ID or profile and AWS region. |
| `ThrottlingException` | Keep `maxTokens` explicit; reduce requests and check Bedrock quotas. SDK uses adaptive retries. |
| Browser reports request failed | Inspect app logs: `sudo journalctl -u bedrock-app -n 100`. |
| EC2 application inaccessible | Check SG inbound port, instance public IP, service state and local `/health` endpoint. |
| User data didn't execute | `sudo cloud-init status --long` and `sudo tail -100 /var/log/cloud-init-output.log`. |
| `Unable to locate credentials` | Configure SSO locally or attach EC2 IAM instance profile. |

Never paste your AWS keys, tokens or private logs into a public GitHub issue.


### Project roadmap

**Phase 1 (implemented):** Flask browser chat, Amazon Bedrock Converse API, limited browser conversation history, Nova Micro default, offline tests, IAM example, EC2 user-data setup.

**Phase 2 (planned):** optional response streaming (`converse_stream`), model selector, DynamoDB conversation persistence, CloudWatch dashboards.

**Phase 3 (planned):** document Q&A with Amazon Bedrock Managed Knowledge Bases and supported connectors; ingestion, retrieval, source citations, IAM controls and clear cost accounting. No RAG resources are provisioned in Phase 1.

**Phase 4 (planned):** production deployment through API Gateway/Lambda or autoscaled EC2, Cognito authentication, WAF, HTTPS, structured logs, IAM least privilege, Terraform and CI/CD.

**Phase 5 (planned):** Bedrock Guardrails and AgentCore for approved action-taking tools, with strict tool-input validation.


## IAM policy — copy and paste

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

## EC2 user data — copy and paste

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

## Practical exercises

| Exercise | Expected result |
|---|---|
| Verify AWS identity and model catalog | Authorized identity and supported model ID |
| Invoke Converse from CLI | Model-generated text |
| Start Flask locally | Browser chat and healthy endpoint |
| Ask a follow-up question | Context retained within the latest five completed turns |
| Run mocked unit tests | No live inference calls |
| Deploy EC2 using user data | Gunicorn service starts automatically |
| Inspect systemd logs | Diagnose application errors |
| Clean up lab resources | Avoid unnecessary ongoing charges |

## Official AWS references

- [Bedrock user guide](https://docs.aws.amazon.com/bedrock/latest/userguide/what-is-bedrock.html)
- [Converse API](https://docs.aws.amazon.com/bedrock/latest/APIReference/API_runtime_Converse.html)
- [Supported models](https://docs.aws.amazon.com/bedrock/latest/userguide/models-supported.html)
- [Bedrock pricing](https://aws.amazon.com/bedrock/pricing/)

## Validation status

Repository contents verified on GitHub. Offline test execution and live AWS deployment have not been verified. The example uses Nova Micro in us-east-1; confirm current model availability and permissions before invoking. CloudWatch log shipping, authentication, RAG and serverless deployment are future extensions, not implemented features.
