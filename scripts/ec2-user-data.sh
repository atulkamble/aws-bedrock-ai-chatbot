#!/bin/bash
set -euxo pipefail
dnf install -y python3 python3-pip git
id ec2-user
git clone https://github.com/atulkamble/aws-bedrock-ai-chatbot.git /opt/bedrock-app
cd /opt/bedrock-app
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
chown -R ec2-user:ec2-user /opt/bedrock-app
cat > /etc/systemd/system/bedrock-app.service <<'EOF'
[Unit]
Description=Amazon Bedrock AI Chatbot
Wants=network-online.target
After=network-online.target
[Service]
User=ec2-user
WorkingDirectory=/opt/bedrock-app
Environment=AWS_REGION=us-east-1
Environment=BEDROCK_MODEL_ID=amazon.nova-micro-v1:0
ExecStart=/opt/bedrock-app/.venv/bin/gunicorn --workers 2 --timeout 120 --bind 0.0.0.0:5000 app:app
Restart=on-failure
RestartSec=5
NoNewPrivileges=true
ProtectSystem=full
ProtectHome=true
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now bedrock-app
