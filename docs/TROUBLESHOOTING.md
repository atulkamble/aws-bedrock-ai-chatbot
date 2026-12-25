# Troubleshooting

## `ProfileNotFound: The config profile (bedrock-lab) could not be found`

This occurs **before** any Bedrock API request. Python packages may be installed correctly; Boto3 cannot find the AWS profile named by `AWS_PROFILE`.

Inspect the AWS CLI configuration on macOS/Linux:

```bash
aws configure list-profiles
printf 'AWS_PROFILE=%s\n' "${AWS_PROFILE:-<unset>}"
aws configure list
```

Choose **one** supported authentication approach:

**A. Use existing default credentials (if configured and authorized):**

```bash
unset AWS_PROFILE
aws sts get-caller-identity
export AWS_REGION=us-east-1
bash scripts/run-local.sh
```

**B. Use an existing named profile:**

```bash
aws configure list-profiles
export AWS_PROFILE=<your-existing-profile>
aws sts get-caller-identity
bash scripts/run-local.sh
```

**C. Create an IAM Identity Center profile (only if your organization uses SSO):**

```bash
aws configure sso --profile bedrock-lab
aws sso login --profile bedrock-lab
aws sts get-caller-identity --profile bedrock-lab
export AWS_PROFILE=bedrock-lab
bash scripts/run-local.sh
```

If you do not have IAM Identity Center, use an approved IAM role or other authorized AWS credential mechanism; do not invent an SSO start URL. Avoid static long-lived access keys where possible. Do not commit AWS secrets.

For a clean local install, run `bash scripts/setup-local.sh` first. The app does not automatically read `.env`.

## Other issues

| Symptom | Check |
| --- | --- |
| `ProfileNotFound` | `AWS_PROFILE` must match `aws configure list-profiles`; unset it for default credential-chain resolution. |
| `Unable to locate credentials` | Configure AWS credentials or SSO locally, or attach an EC2 IAM role when on EC2. |
| SSO token expired | Run `aws sso login --profile <profile-name>`. |
| `AccessDeniedException` | Confirm `aws sts get-caller-identity`, IAM `bedrock:InvokeModel`, model/profile resource ARNs, region and any SCP. |
| `ValidationException: on-demand throughput isn't supported` | Choose a supported Bedrock inference profile and update IAM/model configuration. |
| `ResourceNotFoundException` | Verify model ID or inference profile and `AWS_REGION`. |
| `ThrottlingException` | Reduce request rate; check Bedrock quotas and token caps. SDK uses adaptive retries. |
| Browser reports request failed / chat returns HTTP 502 | Inspect the Flask terminal or `sudo journalctl -u bedrock-app -n 100` on EC2. |
| EC2 application inaccessible | Check security group inbound rules, public IP, service state and local `/health`. |
| EC2 user data didn't execute | Check `sudo cloud-init status --long` and `sudo tail -100 /var/log/cloud-init-output.log`. |

A successful `GET /health` verifies Flask only. Use a chat request to validate Bedrock inference; that call can incur charges. Never paste access keys, temporary tokens or private logs into GitHub issues.
