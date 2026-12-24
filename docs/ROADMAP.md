# Project roadmap

**Phase 1 (implemented):** Flask browser chat, Amazon Bedrock Converse API, limited browser conversation history, Nova Micro default, offline tests, IAM example, EC2 user-data setup.

**Phase 2 (planned):** optional response streaming (`converse_stream`), model selector, DynamoDB conversation persistence, CloudWatch dashboards.

**Phase 3 (planned):** document Q&A with Amazon Bedrock Managed Knowledge Bases and supported connectors; ingestion, retrieval, source citations, IAM controls and clear cost accounting. No RAG resources are provisioned in Phase 1.

**Phase 4 (planned):** production deployment through API Gateway/Lambda or autoscaled EC2, Cognito authentication, WAF, HTTPS, structured logs, IAM least privilege, Terraform and CI/CD.

**Phase 5 (planned):** Bedrock Guardrails and AgentCore for approved action-taking tools, with strict tool-input validation.
