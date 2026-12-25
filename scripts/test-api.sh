#!/usr/bin/env bash
set -euo pipefail
BASE_URL="${BASE_URL:-http://127.0.0.1:5000}"
curl -fsS --max-time 15 "$BASE_URL/health"
echo
curl -fsS --max-time 180 -H 'Content-Type: application/json' -d '{"messages":[{"role":"user","text":"Explain AWS VPC in one sentence."}]}' "$BASE_URL/chat"
echo
