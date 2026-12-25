#!/usr/bin/env bash
set -euo pipefail
cd /opt/bedrock-app
if [[ "$(id -un)" != "ec2-user" ]]; then echo "Run as ec2-user"; exit 1; fi
git pull --ff-only origin main
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python -m unittest discover -s tests -v
sudo systemctl restart bedrock-app
sudo systemctl is-active bedrock-app
for i in {1..15}; do
  if curl -fsS --max-time 3 http://127.0.0.1:5000/health; then echo; exit 0; fi
  sleep 2
done
echo "Health check failed; inspect service logs" >&2
exit 1
