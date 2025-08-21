#!/usr/bin/env bash
set -euo pipefail

# -----------------------------
# Configuration
# -----------------------------
DEPLOY_SCRIPT="./deploy-harbor.sh"
HELM_RELEASE_NAME="${HELM_RELEASE_NAME:-my-harbor}"
HELM_NAMESPACE="${HELM_NAMESPACE:-registry}"
HELM_VALUES_FILE="${HELM_VALUES_FILE:-my-values.yaml}"

# -----------------------------
# Ensure the deploy script is executable
# -----------------------------
if [[ ! -f "$DEPLOY_SCRIPT" ]]; then
  echo "❌ Error: $DEPLOY_SCRIPT not found."
  exit 1
fi

chmod +x "$DEPLOY_SCRIPT"

# -----------------------------
# Run Harbor Deployment
# -----------------------------
echo "🚀 Deploying Harbor with Helm release: $HELM_RELEASE_NAME in namespace: $HELM_NAMESPACE"
HELM_RELEASE_NAME="$HELM_RELEASE_NAME" \
HELM_NAMESPACE="$HELM_NAMESPACE" \
HELM_VALUES_FILE="$HELM_VALUES_FILE" \
"$DEPLOY_SCRIPT"

# -----------------------------
# Post-Deployment Validation
# -----------------------------
echo "⏳ Waiting for Harbor pods to be ready..."
kubectl wait --namespace "$HELM_NAMESPACE" \
  --for=condition=Ready pods \
  --all \
  --timeout=5m

echo
echo "✅ Harbor deployment complete. Summary:"
echo "---------------------------------------"
kubectl get all -n "$HELM_NAMESPACE"
echo
kubectl get ingress -n "$HELM_NAMESPACE"
echo
kubectl get pvc -n "$HELM_NAMESPACE"
