#!/usr/bin/env bash
# AWS Bedrock AI Chatbot — carefully scoped lab cleanup
# Maintainer: Atul Kamble | https://atulkamble.com/
# Default: read-only preview. Requires explicit instance and VPC IDs to avoid name collisions.
set -euo pipefail

REGION="${AWS_REGION:-us-east-1}"
PROFILE_ARGS=()
INSTANCE_ID=""
VPC_ID=""
APPLY=0
REMOVE_IAM=0
ROLE="BedrockEC2Role"
POLICY="BedrockNovaMicroInvokePolicy"
SG_NAME="bedrock-chat-sg"

usage() {
  cat <<'HELP'
Usage:
  bash scripts/delete-aws-resources.sh --instance-id i-0123456789abcdef0 --vpc-id vpc-0123456789abcdef0 [--region us-east-1] [--profile PROFILE] [--apply] [--remove-iam]

Default is PREVIEW ONLY. --apply executes deletion after interactive confirmation.
--remove-iam additionally removes the project's role, instance profile and managed policy
only after verifying the expected names and that no other instance profile uses the role.
Use separate approval for IAM removal; never run against shared resources.
Does NOT delete VPCs/subnets, custom KMS keys, budgets, snapshots, or unrelated resources.
HELP
}
fail() { echo "ERROR: $*" >&2; exit 1; }
aws_cmd() { aws --region "$REGION" "${PROFILE_ARGS[@]}" "$@"; }
while (($#)); do
  case "$1" in
    --instance-id|--vpc-id|--region|--profile)
      (($# >= 2)) || fail "Missing value for $1"
      case "$1" in
        --instance-id) INSTANCE_ID="$2";;
        --vpc-id) VPC_ID="$2";;
        --region) REGION="$2";;
        --profile) PROFILE_ARGS=(--profile "$2");;
      esac
      shift 2;;
    --apply) APPLY=1; shift;;
    --remove-iam) REMOVE_IAM=1; shift;;
    -h|--help) usage; exit 0;;
    *) fail "Unknown option $1";;
  esac
done

[[ "$INSTANCE_ID" =~ ^i-[0-9a-f]{8,17}$ ]] || fail "Supply a valid --instance-id"
[[ "$VPC_ID" =~ ^vpc-[0-9a-f]{8,17}$ ]] || fail "Supply a valid --vpc-id"
command -v aws >/dev/null || fail "Install AWS CLI v2"
ACCOUNT="$(aws_cmd sts get-caller-identity --query Account --output text)"
echo "AWS account: $ACCOUNT | Region: $REGION"
echo "Target EC2 instance: $INSTANCE_ID | VPC: $VPC_ID"
INSTANCE_STATE="$(aws_cmd ec2 describe-instances --instance-ids "$INSTANCE_ID" --query 'Reservations[0].Instances[0].State.Name' --output text)"
[[ "$INSTANCE_STATE" != "terminated" && "$INSTANCE_STATE" != "None" ]] || fail "Instance not active/found"
FOUND_VPC="$(aws_cmd ec2 describe-instances --instance-ids "$INSTANCE_ID" --query 'Reservations[0].Instances[0].VpcId' --output text)"
[[ "$FOUND_VPC" == "$VPC_ID" ]] || fail "Instance belongs to a different VPC"
NAME="$(aws_cmd ec2 describe-tags --filters "Name=resource-id,Values=$INSTANCE_ID" "Name=key,Values=Name" --query 'Tags[0].Value' --output text)"
[[ "$NAME" == "bedrock-ai-server" ]] || fail "Instance Name tag '$NAME' does not match bedrock-ai-server"
PROFILE_ARN="$(aws_cmd ec2 describe-instances --instance-ids "$INSTANCE_ID" --query 'Reservations[0].Instances[0].IamInstanceProfile.Arn' --output text)"
if [[ "$PROFILE_ARN" != "None" ]]; then
  PROFILE_NAME="${PROFILE_ARN##*/}"
  INSTANCE_ROLE="$(aws_cmd iam get-instance-profile --instance-profile-name "$PROFILE_NAME" --query 'InstanceProfile.Roles[0].RoleName' --output text)"
  [[ "$INSTANCE_ROLE" == "$ROLE" ]] || fail "Instance has a different IAM role: $INSTANCE_ROLE"
else
  PROFILE_NAME=""
  echo "WARNING: instance has no IAM profile; check it is the intended lab instance."
fi

SG_ID="$(aws_cmd ec2 describe-security-groups --filters "Name=vpc-id,Values=$VPC_ID" "Name=group-name,Values=$SG_NAME" --query 'SecurityGroups[0].GroupId' --output text)"
[[ "$SG_ID" != "None" ]] || SG_ID=""
if [[ -n "$SG_ID" ]]; then
  SG_COUNT="$(aws_cmd ec2 describe-network-interfaces --filters "Name=group-id,Values=$SG_ID" --query 'length(NetworkInterfaces)' --output text)"
  echo "Lab security group: $SG_ID (associated network interfaces: $SG_COUNT)"
fi
echo "Instance: $INSTANCE_ID ($NAME, $INSTANCE_STATE)"
echo "IAM role: $ROLE (remove IAM: $REMOVE_IAM)"
echo "No shared VPC, KMS, budgets, snapshots or arbitrary EBS volumes are deleted."
echo "Root EBS volume deletion follows the instance DeleteOnTermination setting."

if (( ! APPLY )); then
  echo "PREVIEW COMPLETE — no changes made. Re-run with --apply after verifying account and IDs."
  exit 0
fi

read -r -p "To terminate $INSTANCE_ID in AWS account $ACCOUNT, type DELETE-$INSTANCE_ID: " ANSWER
[[ "$ANSWER" == "DELETE-$INSTANCE_ID" ]] || fail "Confirmation did not match"
aws_cmd ec2 terminate-instances --instance-ids "$INSTANCE_ID" >/dev/null
echo "Waiting for EC2 termination..."
aws_cmd ec2 wait instance-terminated --instance-ids "$INSTANCE_ID"
echo "EC2 instance terminated."

if [[ -n "$SG_ID" ]]; then
  # AWS will refuse removal if group is still referenced; do not force.
  if aws_cmd ec2 delete-security-group --group-id "$SG_ID"; then
    echo "Deleted lab security group $SG_ID"
  else
    echo "WARNING: Could not delete $SG_ID; check ENI dependencies and delete manually if appropriate." >&2
  fi
fi

if (( REMOVE_IAM )); then
  read -r -p "To delete IAM role/profile/policy $ROLE, type DELETE-IAM: " IAM_ANSWER
  [[ "$IAM_ANSWER" == "DELETE-IAM" ]] || { echo "IAM cleanup skipped."; exit 0; }
  # IAM is account-global; require role to be unattached from all other instance profiles.
  if aws iam "${PROFILE_ARGS[@]}" get-role --role-name "$ROLE" >/dev/null 2>&1; then
    PROFILE_LIST="$(aws iam "${PROFILE_ARGS[@]}" list-instance-profiles-for-role --role-name "$ROLE" --query 'InstanceProfiles[].InstanceProfileName' --output text)"
    for P in $PROFILE_LIST; do
      [[ -z "$PROFILE_NAME" || "$P" == "$PROFILE_NAME" ]] || fail "Role used by another profile ($P); IAM cleanup halted"
    done
    if [[ -n "$PROFILE_NAME" ]]; then
      aws iam "${PROFILE_ARGS[@]}" remove-role-from-instance-profile --instance-profile-name "$PROFILE_NAME" --role-name "$ROLE"
      aws iam "${PROFILE_ARGS[@]}" delete-instance-profile --instance-profile-name "$PROFILE_NAME"
    fi
    POLICY_ARN="arn:aws:iam::$ACCOUNT:policy/$POLICY"
    ATTACHED="$(aws iam "${PROFILE_ARGS[@]}" list-entities-for-policy --policy-arn "$POLICY_ARN" --query 'length(PolicyRoles)+length(PolicyUsers)+length(PolicyGroups)' --output text 2>/dev/null || echo missing)"
    if [[ "$ATTACHED" != "missing" ]]; then
      [[ "$ATTACHED" == "1" ]] || fail "Policy is attached to other entities or not attached; manual review required"
      aws iam "${PROFILE_ARGS[@]}" detach-role-policy --role-name "$ROLE" --policy-arn "$POLICY_ARN"
    fi
    OTHER="$(aws iam "${PROFILE_ARGS[@]}" list-attached-role-policies --role-name "$ROLE" --query 'length(AttachedPolicies)' --output text)"
    [[ "$OTHER" == "0" ]] || fail "Role has additional managed policies; manual review required"
    INLINE="$(aws iam "${PROFILE_ARGS[@]}" list-role-policies --role-name "$ROLE" --query 'length(PolicyNames)' --output text)"
    [[ "$INLINE" == "0" ]] || fail "Role has inline policies; manual review required"
    aws iam "${PROFILE_ARGS[@]}" delete-role --role-name "$ROLE"
    if [[ "$ATTACHED" != "missing" ]]; then
      VERSIONS="$(aws iam "${PROFILE_ARGS[@]}" list-policy-versions --policy-arn "$POLICY_ARN" --query 'Versions[?IsDefaultVersion==`false`].VersionId' --output text)"
      for VERSION in $VERSIONS; do aws iam "${PROFILE_ARGS[@]}" delete-policy-version --policy-arn "$POLICY_ARN" --version-id "$VERSION"; done
      aws iam "${PROFILE_ARGS[@]}" delete-policy --policy-arn "$POLICY_ARN"
    fi
    echo "IAM cleanup complete."
  else
    echo "IAM role not found; skipped IAM cleanup."
  fi
fi

echo "Done. Check EC2 volumes, snapshots, Elastic IPs, Cost Explorer, and AWS Budgets manually."
echo "Bedrock on-demand models do not require deletion. Usage already incurred remains billable."
