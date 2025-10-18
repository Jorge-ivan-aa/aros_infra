#!/bin/bash
set -euo pipefail

# ===============================
# VM Configuration
# ===============================
VM_NAME="aros-vm"
ZONE="us-east1-b"


# ===============================
# Actions
# ===============================

ACTION=${1:-}

case "$ACTION" in
  start)
    echo "Starting VM '$VM_NAME'..."
    gcloud compute instances start "$VM_NAME" --zone="$ZONE"
    ;;
  stop)
    echo "Stopping VM '$VM_NAME'..."
    gcloud compute instances stop "$VM_NAME" --zone="$ZONE"
    ;;
  delete)
    read -p "Are you sure you want to stop and delete VM '$VM_NAME'? [y/N]: " CONFIRM
    if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
      echo "Stopping VM '$VM_NAME'..."
      gcloud compute instances stop "$VM_NAME" --zone="$ZONE" || true
      echo "Deleting VM '$VM_NAME'..."
      gcloud compute instances delete "$VM_NAME" --zone="$ZONE" --quiet
    else
      echo "Aborted."
    fi
    ;;
  status)
    gcloud compute instances describe "$VM_NAME" --zone="$ZONE" \
      --format="table(name,status,zone)"
    ;;
  ssh)
    echo "Connecting to VM '$VM_NAME' via SSH..."
    gcloud compute ssh "$VM_NAME" --zone="$ZONE"
    ;;
  
  ip)
    echo "Fetching external IP for VM '$VM_NAME'..."
    gcloud compute instances describe "$VM_NAME" \
      --zone="$ZONE" \
      --format="get(networkInterfaces[0].accessConfigs[0].natIP)"
    ;;
esac

echo "Done."
