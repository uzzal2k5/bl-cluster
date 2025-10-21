#!/bin/bash
# generate-keycloak-rbac-kubeconfig.sh
# -------------------------------------------------------------------------
# kubeconfig-template.sh
# Purpose  : Generate namespace-specific [oidc] kubeconfig using CA certificate
# Author   : MD SHAFIQUL ISLAM (Uzzal)
# Email    : uzzal2k5@gmail.com
# Mobile   : +880-1715519132
# Company: Banglalink
# Signature: 1a2b3c4d-5678-90ef-gh12-ijkl34567890
# Version  : 1.1
# Created: 2025-09-02
# -------------------------------------------------------------------------
# Usage:
# 1. Update Configuration As per Environment
# 2. Run : ./create-user-kubeconfig.sh -u <username> -p <password> -c <context-name> -n <namespace>

set -euo pipefail

# -----------------------
# Configuration
# -----------------------
NAMESPACE="default"
API_SERVER="https://cmk8sapi.banglalink.net:6443"
CA_DATA="LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSURCVENDQWUyZ0F3..."# truncated
REALM_URL="https://cmk8skclock.banglalink.net:8443/realms/banglalink-k8s"
CLIENT_ID="k8s-cmdr-client"
CLUSTER_NAME="kubernetes"

# Default output kubeconfig file (do not overwrite the main config by default)
OUTPUT_KUBECONFIG="${HOME}/.kube/${CLUSTER_NAME}-${USERNAME}.config"
mkdir -p "$(dirname "$OUTPUT_KUBECONFIG")"

# -----------------------
# Parse CLI arguments
# -----------------------
while getopts "u:p:c:n:o:" opt; do
  case $opt in
    u) USERNAME="$OPTARG" ;;
    p) PASSWORD="$OPTARG" ;;
    c) CONTEXT_NAME="$OPTARG" ;;
    n) NAMESPACE="$OPTARG" ;;
    o) OUTPUT_KUBECONFIG="$OPTARG" ;;
    *) echo "Usage: $0 -u <username> -p <password> -c <context-name> -n <namespace> [-o <output-kubeconfig>]"; exit 1 ;;
  esac
done

if [ -z "${USERNAME:-}" ] || [ -z "${PASSWORD:-}" ] || [ -z "${CONTEXT_NAME:-}" ] || [ -z "${NAMESPACE:-}" ]; then
  echo "Error: username, password, context name, and namespace are required"
  exit 1
fi

# -----------------------
# Generate kubeconfig dynamically
# -----------------------
cat > "$OUTPUT_KUBECONFIG" <<EOF
apiVersion: v1
kind: Config
clusters:
- name: $CLUSTER_NAME
  cluster:
    server: $API_SERVER
    certificate-authority-data: $CA_DATA

users:
- name: oidc
  user:
    exec:
      apiVersion: client.authentication.k8s.io/v1
      command: kubectl
      args:
        - oidc-login
        - get-token
        - --oidc-issuer-url=$REALM_URL
        - --oidc-client-id=$CLIENT_ID
        - --username=$USERNAME
        - --password=$PASSWORD
      interactiveMode: Never
      provideClusterInfo: false

contexts:
- name: $CONTEXT_NAME
  context:
    cluster: $CLUSTER_NAME
    user: oidc
    namespace: $NAMESPACE

current-context: $CONTEXT_NAME
EOF

# -----------------------
# Set the new context as current
# -----------------------
kubectl --kubeconfig="$OUTPUT_KUBECONFIG" config use-context "$CONTEXT_NAME"

echo "Kubeconfig generated at $OUTPUT_KUBECONFIG"
echo "You can now run: kubectl --kubeconfig=$OUTPUT_KUBECONFIG get pods -n $NAMESPACE"
