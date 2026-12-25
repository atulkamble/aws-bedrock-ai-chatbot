# Run the Amazon Bedrock AI Chatbot locally

This guide matches the current `app.py`: a Flask web app on **127.0.0.1:5000** with Boto3 calling the Amazon Bedrock **Converse** API. Run it on macOS, Linux, or Windows; AWS credentials and an allowed model are required to get AI responses.

> **Important:** `.env.example` is a configuration reference only. The current app does **not** load a `.env` file automatically. Set environment variables in the terminal as shown below. Never commit AWS secrets.

## 1. Prerequisites

- Git and Python 3.10 or later (`python3 --version`, or `py -3 --version` on Windows).
- AWS CLI v2 (`aws --version`).
- An AWS account, working credentials via IAM Identity Center (SSO) or an approved role, and permission to call a Bedrock model using `bedrock:InvokeModel`.
- A compatible Bedrock model or inference profile in your selected AWS Region. Availability and permissions vary; using a model may incur charges.

Install Git, Python, and AWS CLI before continuing if those commands aren't available.

## 2. Configure AWS authentication

**First inspect your existing AWS profiles:**

```bash
aws configure list-profiles
printf 'AWS_PROFILE=%s\\n' "${AWS_PROFILE:-<unset>}"
```

**If a working `default` profile exists**, run `unset AWS_PROFILE` and `aws sts get-caller-identity`, then proceed to the local installation. **If another named profile exists**, export its actual name (for example, `export AWS_PROFILE=your-profile`) and verify it with `aws sts get-caller-identity`.

**If your organization uses IAM Identity Center (SSO)** and you specifically want a new `bedrock-lab` profile, run the following once and supply your organization's SSO start URL, region, account and role when prompted:

```bash
aws configure sso --profile bedrock-lab
aws sso login --profile bedrock-lab
aws sts get-caller-identity --profile bedrock-lab
```

If you do not use AWS IAM Identity Center, use an authorized alternative credential source. Do not run the SSO steps without valid organization SSO details. Never put credentials into source code or `.env`.

Catalog discovery requires separate permissions such as bedrock:ListFoundationModels and bedrock:ListInferenceProfiles; the supplied inference-only policy does not grant these. Ask your administrator if needed.

**Check model options** (replace `us-east-1` if needed):

```bash
aws bedrock list-foundation-models --region us-east-1 --profile bedrock-lab --query 'modelSummaries[].modelId'
aws bedrock list-inference-profiles --region us-east-1 --profile bedrock-lab
```

The repository's example model is `amazon.nova-micro-v1:0`. Select a model **and invocation mode** supported by your account and region. Some models require an inference profile instead of the base model ID. Grant `bedrock:InvokeModel` to the applicable model/profile resources and check organization restrictions. The example IAM policy in [iam/bedrock-policy.json](../iam/bedrock-policy.json) targets only Nova Micro in us-east-1 and may need changes for another model/profile.

## 3A. macOS / Linux: install and run

```bash
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git
cd aws-bedrock-ai-chatbot

python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt

# ONLY select bedrock-lab if 'aws configure list-profiles' lists it.
# Otherwise, use an existing profile or 'unset AWS_PROFILE' for default credentials.
aws configure list-profiles
export AWS_PROFILE=bedrock-lab
export AWS_REGION=us-east-1
export BEDROCK_MODEL_ID=amazon.nova-micro-v1:0
export MAX_OUTPUT_TOKENS=512

aws sts get-caller-identity
python app.py
```

Open **http://127.0.0.1:5000/** in the browser.

On subsequent runs:

```bash
cd aws-bedrock-ai-chatbot
source .venv/bin/activate
export AWS_PROFILE=bedrock-lab AWS_REGION=us-east-1 BEDROCK_MODEL_ID=amazon.nova-micro-v1:0
python app.py
```

If your SSO credentials have expired, run `aws sso login --profile bedrock-lab` again.

## 3B. Windows PowerShell: install and run

```powershell
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git
cd aws-bedrock-ai-chatbot

py -3 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt

$env:AWS_PROFILE = "bedrock-lab"
$env:AWS_REGION = "us-east-1"
$env:BEDROCK_MODEL_ID = "amazon.nova-micro-v1:0"
$env:MAX_OUTPUT_TOKENS = "512"

aws sts get-caller-identity
python app.py
```

Open **http://127.0.0.1:5000/** in the browser.

If PowerShell blocks activation, use `\.venv\Scripts\python.exe -m pip install -r requirements.txt` and `\.venv\Scripts\python.exe app.py` instead of changing your machine-wide execution policy. Set the `$env:` variables in the same PowerShell session.

## 4. Verify locally

Keep the Flask terminal running. Open a **second terminal** and run:

```bash
curl http://127.0.0.1:5000/health
```

Expected result: `{"status":"ok"}`.

Test the chat API (this calls Bedrock and may cost money):

```bash
curl -X POST http://127.0.0.1:5000/chat \
  -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","text":"Explain Amazon S3 in one sentence."}]}'
```

In **PowerShell**, use `Invoke-RestMethod` rather than relying on the `curl` alias:

```powershell
Invoke-RestMethod http://127.0.0.1:5000/health
$body = @{ messages = @(@{ role = "user"; text = "Explain Amazon S3 in one sentence." }) } | ConvertTo-Json -Depth 5
Invoke-RestMethod -Uri http://127.0.0.1:5000/chat -Method Post -ContentType "application/json" -Body $body
```

A successful chat response contains `response`, `model`, `usage`, and `stopReason`. Note: `/health` only proves Flask is alive—it **does not** test Bedrock permissions.

To run the **offline** mocked tests without invoking Bedrock:

```bash
python -m unittest discover -s tests -v
```

Stop the server with **Ctrl+C**. To leave the virtual environment, run `deactivate`.

## 5. Troubleshooting

| Symptom | Fix |
| --- | --- |
| `aws: command not found` | Install AWS CLI v2 and open a fresh terminal. |
| `ModuleNotFoundError: flask` or `boto3` | Activate `.venv` and run `python -m pip install -r requirements.txt`. |
| `ProfileNotFound` | The exported profile does not exist. Run `aws configure list-profiles`, choose an existing profile, configure SSO if applicable, or `unset AWS_PROFILE` for valid default credentials. |
| `Unable to locate credentials` | Set `AWS_PROFILE` in the same terminal; use `aws sso login --profile bedrock-lab`, then `aws sts get-caller-identity`. |
| `AccessDeniedException` | Confirm the current AWS identity, region, `bedrock:InvokeModel` permission, supported model or inference-profile ARNs, and account/organization policy. |
| `ValidationException` for throughput | The chosen model may require an inference profile. Select an appropriate profile and update `BEDROCK_MODEL_ID` and IAM. |
| `ResourceNotFoundException` | Check the exact model/profile ID and `AWS_REGION`. |
| `Address already in use` | Free port 5000; this version of `app.py` binds to 127.0.0.1:5000. |
| `/health` works, but chat returns 502 | Check the Flask terminal for the Boto3 error; verify credentials and model invocation rights. |
| Edited `.env` but nothing changed | This app doesn't load `.env`; export variables in the active terminal instead. |

For EC2 deployment, follow [EC2_DEPLOYMENT.md](EC2_DEPLOYMENT.md). The local Flask server is intended for development, not public exposure. Do not expose the unauthenticated chat endpoint publicly: inference can generate charges. See [security and cost](SECURITY_COST.md).


## Missing profile quick fix (macOS/Linux)

If `python app.py` fails with `botocore.exceptions.ProfileNotFound: The config profile (bedrock-lab) could not be found`, check whether the example profile exists:

```bash
aws configure list-profiles
```

To use valid **default** credentials instead:

```bash
unset AWS_PROFILE
export AWS_REGION=us-east-1 BEDROCK_MODEL_ID=amazon.nova-micro-v1:0 MAX_OUTPUT_TOKENS=512
aws sts get-caller-identity
bash scripts/run-local.sh
```

Or, to create the named profile if your organization supports SSO:

```bash
aws configure sso --profile bedrock-lab
aws sso login --profile bedrock-lab
export AWS_PROFILE=bedrock-lab
aws sts get-caller-identity
bash scripts/run-local.sh
```

`scripts/run-local.sh` now checks that an explicitly selected AWS profile exists and that STS identity resolution succeeds *before* starting Flask. For more diagnostic details, see [Troubleshooting](TROUBLESHOOTING.md).
