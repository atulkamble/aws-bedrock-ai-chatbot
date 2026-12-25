#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

test -x .venv/bin/python || { echo "ERROR: Virtual environment missing. Run: bash scripts/setup-local.sh" >&2; exit 1; }
command -v aws >/dev/null 2>&1 || { echo "ERROR: AWS CLI not found. Install AWS CLI v2." >&2; exit 1; }

export AWS_REGION="${AWS_REGION:-us-east-1}"
export BEDROCK_MODEL_ID="${BEDROCK_MODEL_ID:-amazon.nova-micro-v1:0}"
export MAX_OUTPUT_TOKENS="${MAX_OUTPUT_TOKENS:-512}"

if [[ -n "${AWS_PROFILE:-}" ]]; then
  if ! aws configure list-profiles | grep -Fxq -- "$AWS_PROFILE"; then
    echo "ERROR: AWS_PROFILE='$AWS_PROFILE' does not exist." >&2
    echo "Available profiles:" >&2
    aws configure list-profiles >&2
    echo "Fix: configure an approved profile (e.g. aws configure sso --profile $AWS_PROFILE)," >&2
    echo "or unset AWS_PROFILE to use the default credential chain." >&2
    exit 1
  fi
fi

echo "Checking AWS credentials..."
if ! aws sts get-caller-identity; then
  echo "ERROR: AWS credentials could not be verified." >&2
  echo "For an SSO profile, run: aws sso login --profile <profile-name>" >&2
  echo "For default credentials, check 'aws configure list' or your role/credential provider." >&2
  exit 1
fi

echo "Starting Flask on http://127.0.0.1:5000 (model: $BEDROCK_MODEL_ID; region: $AWS_REGION)"
exec .venv/bin/python app.py
