#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
test -x .venv/bin/python || { echo "Run bash scripts/setup-local.sh first"; exit 1; }
export AWS_REGION="${AWS_REGION:-us-east-1}"
export BEDROCK_MODEL_ID="${BEDROCK_MODEL_ID:-amazon.nova-micro-v1:0}"
export MAX_OUTPUT_TOKENS="${MAX_OUTPUT_TOKENS:-512}"
aws sts get-caller-identity
exec .venv/bin/python app.py
