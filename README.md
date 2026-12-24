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
 User[Web Browser] --> Flask[Flask on EC2 or local]
 Flask --> SDK[Boto3 Bedrock Runtime]
 SDK --> Model[Amazon Bedrock Foundation Model]
 Flask -.-> IAM[IAM Role]
 Flask -.-> Logs[CloudWatch / systemd]
```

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

## Quick start (macOS/Linux)
```bash
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git
cd aws-bedrock-ai-chatbot
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
aws sts get-caller-identity
export AWS_REGION=us-east-1
export BEDROCK_MODEL_ID=amazon.nova-micro-v1:0
python app.py
```
Open **http://127.0.0.1:5000**.

**Windows users:** Follow [docs/LOCAL_SETUP.md](docs/LOCAL_SETUP.md) for PowerShell commands.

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
