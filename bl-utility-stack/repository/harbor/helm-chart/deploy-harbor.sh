#!/usr/bin/env bash
set -euo pipefail

# -----------------------------
# Default Configurations
# -----------------------------
HELM_RELEASE_NAME=${HELM_RELEASE_NAME:-harbor}
HELM_NAMESPACE=${HELM_NAMESPACE:-harbor}
HELM_REPO_NAME=${HELM_REPO_NAME:-harbor}
HELM_REPO_URL=${HELM_REPO_URL:-https://helm.goharbor.io}
HELM_VALUES_FILE=${HELM_VALUES_FILE:-values.yaml}

# -----------------------------
# Functions
# -----------------------------

function check_prereqs() {
  command -v helm >/dev/null 2>&1 || { echo >&2 "Helm is required but not installed. Aborting."; exit 1; }
  command -v kubectl >/dev/null 2>&1 || { echo >&2 "kubectl is required but not installed. Aborting."; exit 1; }
}

function add_repo() {
  if ! helm repo list | grep -q "^${HELM_REPO_NAME}"; then
    echo "Adding Helm repo: $HELM_REPO_NAME"
    helm repo add "$HELM_REPO_NAME" "$HELM_REPO_URL"
  else
    echo "Helm repo '$HELM_REPO_NAME' already exists. Skipping add."
  fi
  helm repo update
}

function install_harbor() {
  echo "Installing Harbor release: $HELM_RELEASE_NAME in namespace: $HELM_NAMESPACE"
  helm upgrade --install "$HELM_RELEASE_NAME" "$HELM_REPO_NAME/harbor" \
    --namespace "$HELM_NAMESPACE" \
    --create-namespace \
    -f "$HELM_VALUES_FILE"
}

# -----------------------------
# Main Execution
# -----------------------------

check_prereqs
add_repo
install_harbor

echo "✅ Harbor deployment complete."
