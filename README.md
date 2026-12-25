# Amazon Bedrock AI Chatbot

A hands-on cloud and Generative AI project for an illustrative IT training client. Python Flask, Amazon Bedrock Converse and an optional Amazon EC2 deployment.

> Delivery status: source and deployment instructions provided; live AWS deployment and client acceptance remain unverified. This is a restricted training lab, not a production service.

## Delivery navigation

Requirements → objectives → scope → design → implementation → testing → deployment → handover → cleanup → future scope.

## Client requirements and business scenario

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

## Features
- ChatGPT-style responsive dark UI
- Real Amazon Bedrock `Converse` API integration
- Browser-managed multi-turn chat history
- Explicit `maxTokens` limit; adaptive retry configuration
- Input validation, safe DOM rendering and a health endpoint
- No embedded AWS credentials
- IAM least-privilege example and EC2 user-data deployment
- Local macOS/Windows setup and mocked offline unit tests

**Out of scope:** public authentication, HTTPS, persistent storage, RAG, streaming, automated infrastructure provisioning and hard spending limits.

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

### Step 1 — Prepare AWS and verify model access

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

Follow [EC2 deployment](docs/EC2_DEPLOYMENT.md). Create the scoped instance role, configure networking, launch Amazon Linux 2023 using [user data](scripts/ec2-user-data.sh), then verify service status and chat. Do not expose the unauthenticated application to the public internet.

### Step 5 — Operational review

Use [troubleshooting](docs/TROUBLESHOOTING.md) and [security and cost controls](docs/SECURITY_COST.md). Record actual results, review token usage and AWS charges.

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

Demonstrate the architecture, local UI, a technical question and follow-up, token usage, reset, invalid input, offline test results and restricted EC2 access. Record each acceptance criterion as Pass, Fail or Not run, with evidence and any outstanding issue. Share the repository revision, setup guides, IAM policy, deployment script, operating instructions and known limitations. Obtain client approval only after agreed criteria are verified; no approval is implied by this sample.

## Cleanup

After demonstration, terminate lab-only EC2 resources, check EBS and public IP charges, remove unused lab IAM artifacts and review billing. Do not remove unrelated resources. See [cleanup guidance](docs/SECURITY_COST.md).

## Future scope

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

## Maintainer

[Atul Kamble](https://github.com/atulkamble)
