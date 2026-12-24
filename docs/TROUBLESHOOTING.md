# Troubleshooting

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
