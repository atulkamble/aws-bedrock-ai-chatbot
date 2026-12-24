# Local installation: macOS, Linux and Windows

## Prerequisites
- Python 3.10+ and pip
- AWS CLI v2
- An AWS account authorized to invoke an available Amazon Bedrock model
- A configured AWS SSO profile or other short-lived credentials (avoid static credentials)

## Authenticate and verify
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

## macOS/Linux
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

## Windows PowerShell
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

## Offline tests
```bash
python -m unittest discover -s tests -v
```

## Notes
- The local Flask server is development-only.
- Do not commit credentials or AWS configuration files.
- There is no per-user auth, persistence or streaming in this starter.
