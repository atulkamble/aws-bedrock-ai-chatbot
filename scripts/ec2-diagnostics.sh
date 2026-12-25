#!/usr/bin/env bash
set -uo pipefail
sudo cloud-init status --long
sudo systemctl status bedrock-app --no-pager
sudo journalctl -u bedrock-app -n 80 --no-pager
sudo tail -80 /var/log/cloud-init-output.log
curl -fsS --max-time 15 http://127.0.0.1:5000/health
