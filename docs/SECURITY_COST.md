# Security and cost checklist

## IAM
The starter IAM policy grants `bedrock:InvokeModel` for one foundation model only. Assign it to the EC2 instance role; do not embed access keys. For inference profiles, grant access to the profile ARN and routed foundation model ARNs as needed. Avoid `bedrock:*` and broad administrator policies.

## Data security
Never submit secrets or sensitive customer content to a public demo. Use HTTPS and authentication before public use; cap message length and implement per-user rate limits. This starter does **not** implement these public-production protections. Bedrock invocation logging, if enabled, can capture prompts and responses, including PII. Configure encrypted logs, access controls and retention.

## Cost control
Bedrock inference is billed according to the selected model, input and output tokens and region. EC2, EBS, networking and CloudWatch may also cost money. Current prices: https://aws.amazon.com/bedrock/pricing/ . Set AWS Budgets alerts, use short demos, cap output tokens, and avoid provisioned throughput for this lab. The app does not create a KMS key, NAT gateway or vector database.

## Cleanup
Terminate any EC2 instance used only for the lab, remove unattached resources and check remaining charges. Stopping an instance does not necessarily eliminate EBS costs.
