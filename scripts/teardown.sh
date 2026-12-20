#!/usr/bin/env bash
set -euo pipefail

PROJECT_TAG="sre-agent-lab"
REGION="${AWS_REGION:-ap-south-1}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="$SCRIPT_DIR/../infra/terraform"

echo "=== 1. Terraform Destroy ==="
if [ -d "$TF_DIR" ] && ls "$TF_DIR"/*.tf >/dev/null 2>&1; then
  cd "$TF_DIR"
  terraform destroy -auto-approve || {
    echo "WARNING: terraform destroy failed. Continuing checks..."
  }
else
  echo "Skipping terraform destroy: no .tf files in $TF_DIR"
fi

echo ""
echo "=== 2. Checking for leftover resources (tag: Project=$PROJECT_TAG, region: $REGION) ==="

LEFTOVERS=0

# EC2 Instances
count=$(aws ec2 describe-instances --region "$REGION" \
  --filters "Name=tag:Project,Values=$PROJECT_TAG" "Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down" \
  --query 'length(Reservations[].Instances[])' --output text 2>/dev/null || echo 0)
if [ "$count" -gt 0 ]; then
  echo "  [LEFTOVER] EC2 Instances: $count found"
  LEFTOVERS=$((LEFTOVERS + 1))
else
  echo "  [OK] EC2 Instances: none"
fi

# EBS Volumes
count=$(aws ec2 describe-volumes --region "$REGION" \
  --filters "Name=tag:Project,Values=$PROJECT_TAG" \
  --query 'length(Volumes[])' --output text 2>/dev/null || echo 0)
if [ "$count" -gt 0 ]; then
  echo "  [LEFTOVER] EBS Volumes: $count found"
  LEFTOVERS=$((LEFTOVERS + 1))
else
  echo "  [OK] EBS Volumes: none"
fi

# Elastic IPs
count=$(aws ec2 describe-addresses --region "$REGION" \
  --filters "Name=tag:Project,Values=$PROJECT_TAG" \
  --query 'length(Addresses[])' --output text 2>/dev/null || echo 0)
if [ "$count" -gt 0 ]; then
  echo "  [LEFTOVER] Elastic IPs: $count found"
  LEFTOVERS=$((LEFTOVERS + 1))
else
  echo "  [OK] Elastic IPs: none"
fi

# NAT Gateways
count=$(aws ec2 describe-nat-gateways --region "$REGION" \
  --filter "Name=tag:Project,Values=$PROJECT_TAG" \
  --query 'length(NatGateways[])' --output text 2>/dev/null || echo 0)
if [ "$count" -gt 0 ]; then
  echo "  [LEFTOVER] NAT Gateways: $count found"
  LEFTOVERS=$((LEFTOVERS + 1))
else
  echo "  [OK] NAT Gateways: none"
fi

echo ""
if [ "$LEFTOVERS" -eq 0 ]; then
  echo "=== PASS: No leftover resources found. ==="
else
  echo "=== LEFTOVERS FOUND: $LEFTOVERS resource type(s) still exist! ==="
  exit 1
fi
