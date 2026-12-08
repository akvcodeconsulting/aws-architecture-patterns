#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
DEPLOY_DIR="deployment"

ENVS=(dev tst qa prd)
env="${1:-}"

usage() { echo "Usage: $0 <${ENVS[*]// /|}>"; exit 1; }

[[ -z "$env" ]] && { echo "Error: environment is required."; usage; }

case "$env" in
  dev|tst|qa|prd) ;;
  *) echo "Error: invalid environment '$env'."; usage ;;
esac

[[ -d "$DEPLOY_DIR/$env" ]] || { echo "Error: missing folder $DEPLOY_DIR/$env"; exit 1; }

echo "Selected environment: $env"
cd "$DEPLOY_DIR/$env"

terraform init -input=false
terraform workspace select "$env" 2>/dev/null || terraform workspace new "$env"
terraform plan -out=tfplan

if [[ "$env" == "prd" ]]; then
  read -r -p "Apply the plan above to PRODUCTION? Type 'prd' to confirm: " answer
  [[ "$answer" == "prd" ]] || { echo "Aborted."; exit 1; }
fi

terraform apply tfplan
rm -f tfplan
