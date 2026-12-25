# Amazon Linux 2023 EC2 deployment lab

## 1. Choose region and IAM
Use us-east-1 for this lab. Select a compatible model with the Bedrock model catalog and test it. Create an EC2 IAM role with trust for `ec2.amazonaws.com`; attach the least-privilege policy in [iam/bedrock-policy.json](../iam/bedrock-policy.json). This policy is for Nova Micro in us-east-1. An inference profile needs both profile and underlying model resource permissions.

## 2. Create instance
1. Open EC2 → Launch instance.
2. Name it `bedrock-ai-server` and choose Amazon Linux 2023.
3. Choose a small instance size based on current pricing (e.g. t3.micro).
4. Assign the EC2 role above in Advanced details → IAM instance profile.
5. Select a public subnet with an internet gateway route, enable public IPv4 for this lab, and allow outbound HTTPS for package installation, GitHub and Bedrock. Ensure DNS resolution works.
6. Permit SSH port 22 only from your IP or use Systems Manager Session Manager (requires SSM agent, appropriate instance permissions and endpoint connectivity). For a restricted demo, permit TCP 5000 only from your IP.
7. Paste [scripts/ec2-user-data.sh](../scripts/ec2-user-data.sh) into user data.
8. Launch the instance; user data runs only on first boot by default.

## 3. Verify
SSH or connect through Session Manager, then run:
```bash
sudo cloud-init status --wait
sudo tail -100 /var/log/cloud-init-output.log
sudo systemctl status bedrock-app --no-pager
sudo journalctl -u bedrock-app -n 80 --no-pager
curl -fsS http://127.0.0.1:5000/health
```
From your IP, visit `http://INSTANCE_PUBLIC_IP:5000` (lab-only, plain HTTP).

## 4. Production hardening (not implemented by this starter)
Put the application behind HTTPS via an Application Load Balancer and ACM certificate or a properly secured reverse proxy. Add authentication (Cognito or equivalent), application-level authorization, request throttling, WAF, CloudWatch alarms, patching and secrets management. Keep instances private if possible. Restrict IAM permissions and model IDs. Do not expose the demo application openly: anyone with access could generate billable model requests.

## 5. Cleanup
Terminate the instance, verify EBS volumes are removed, release unattached Elastic IPs, and delete temporary IAM artifacts. Review AWS Billing/Cost Explorer. **Never delete unrelated resources.**

## Full AWS Console walkthrough

See [AWS Management Console — complete hands-on deployment](../README.md#aws-management-console--complete-hands-on-deployment) for click-by-click Bedrock, IAM, VPC, EC2, validation and cleanup instructions, including copy-ready policy and user data.
