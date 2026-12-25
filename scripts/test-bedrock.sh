#!/usr/bin/env bash
set -euo pipefail
aws sts get-caller-identity
aws bedrock-runtime converse --region "${AWS_REGION:-us-east-1}" --model-id "${BEDROCK_MODEL_ID:-amazon.nova-micro-v1:0}" --messages '[{"role":"user","content":[{"text":"Explain Amazon S3 in one sentence."}]}]' --inference-config '{"maxTokens":128}'
