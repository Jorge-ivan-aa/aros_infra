#!/bin/bash
set -euo pipefail

DEPLOYMENT_NAME="aros-api-vm"

# ===============================
# Helper
# ===============================
usage() {
  echo "Usage: $0 {deploy|update|delete|status}"
  exit 1
}

ACTION=${1:-}
if [[ -z "$ACTION" ]]; then
  usage
fi

# ===============================
# Actions
# =============================== 
case "$ACTION" in
  deploy)
    echo "Creating deployment '$DEPLOYMENT_NAME'..."
    gcloud deployment-manager deployments create "$DEPLOYMENT_NAME" \
      --config=gcloud.yaml
    ;;
  update)
    echo "Updating deployment '$DEPLOYMENT_NAME'..."
    gcloud deployment-manager deployments update "$DEPLOYMENT_NAME" \
      --config=gcloud.yaml
    ;;
    delete)
    echo "You are about to delete the deployment '$DEPLOYMENT_NAME'."
    echo "This will permanently remove all associated resources (VM, IP, firewall, etc.)."
    read -p "Are you sure you want to continue? (y/N): " CONFIRM
    if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
        echo "Deleting deployment '$DEPLOYMENT_NAME'..."
        gcloud deployment-manager deployments delete "$DEPLOYMENT_NAME" --quiet
        echo "Deployment '$DEPLOYMENT_NAME' deleted."
    else
        echo "Operation cancelled."
    fi
    ;;

  status)
    echo "Deployment status:"
    gcloud deployment-manager deployments describe "$DEPLOYMENT_NAME" \
      --format="yaml" || echo "No deployment found."
    ;;
  *)
    usage
    ;;
esac

echo "Done."