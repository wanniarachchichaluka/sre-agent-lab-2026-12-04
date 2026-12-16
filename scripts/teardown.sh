#!/usr/bin/env bash
set -euo pipefail

PROJECT_TAG="Project=sre-agent-lab"
REGION="${AWS_REGION:-ap-south-1}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="$SCRIPT_DIR/../infra/terraform"

echo "=== 1. Terraform Destroy ==="
if [ -d "$TF_DIR" ] && [ -f "$TF_DIR/main.tf" ]; then
  cd "$TF_DIR"
  terraform destroy -auto-approve || {
    echo "WARNING: terraform destroy failed (maybe not applied yet or bucket missing). Continuing checks..."
  }
else
  echo "Skipping terraform destroy: no main.tf yet in $TF_DIR"
fi

echo ""
echo "=== 2. Checking for leftover resources (tag: $PROJECT_TAG, region: $REGION) ==="

LEFTOVERS=0

check_resources() {
  local name="$1"
  local cmd="$2"
  local count
  count=$(eval "$cmd" | jq 'length')
  if [ "$count" -gt 0 ]; then
    echo " [LEFTOVER] $name: $count found"
    LEFTOVERS=$((LEFTOVERS + 1))
  else
    echo " [OK] $name: none"
  fi
}

# EC2 Instances
check_resources "EC2 Instances" \
  "aws ec2 describe-instances --region $REGION --filters 'Name=tag:Project,Values=sre-agent-lab' 'Name=instance-state-name, Values=pending,running.stopping,stopped,shutting-down'--query 'Reservations[].Instance[]' --output json"

#EBS Voulmes
check_resources "EBS Volumes" \
  "aws ec2 describe-volumes --region $REGION --filters 'Name=tag:Project,Values=sre-agent-lab' --query 'Volumes' --output json"

#Elastic IPs
check_resources "Elastic IPs" \
  "aws ec2 describe-addresses --region $REGION --filters 'Name=tag:Project,Values=sre-agent-lab' --query 'Addresses' --output json"

#NAT Gateways
check_resources "NAT Gateways" \
  "aws ec2 describe-nat-gateways --region $REGION --filter 'Name=tag:Project,Values=sre-agent-lab' --query 'NatGateways' --output json"

echo ""
if ["$LEFTOVERS" -eq 0 ]; then
  echo "=== PASS: No leftover resources found. ==="
else
  echo "=== LEFTOVERS FOUND: $LEFTOVERS resource type(s) still exist! ==="
  echo "Check the AWS Console(EC2, VPC, EBS) in $REGION and delete manually."
  exit 1
fi
EOF
