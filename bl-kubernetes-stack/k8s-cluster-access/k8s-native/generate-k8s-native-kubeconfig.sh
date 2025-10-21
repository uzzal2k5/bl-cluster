#!/bin/bash
# generate-k8s-native-kubeconfig.sh
# -------------------------------------------------------------------------
# Purpose  : Generate user-specific kubeconfig using certificate + key
# Author   : MD SHAFIQUL ISLAM (Uzzal)
# Email    : uzzal2k5@gmail.com
# Mobile   : +880-1715519132
# Company: Banglalink
# Signature: 1a2b3c4d-5678-90ef-gh12-ijkl34567890
# Version  : 1.1
# Created: 2025-09-02
# -------------------------------------------------------------------------
set -euo pipefail

# -----------------------
# Default configuration
# -----------------------
NAMESPACE="default"
API_SERVER="https://cmk8sapi.banglalink.net:6443"
CA_DATA="LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0t..."  # truncated
CLUSTER_NAME="kubernetes"
OUTPUT_KUBECONFIG="${HOME}/.kube/${CLUSTER_NAME}-${USERNAME}.config"
mkdir -p "$(dirname "$OUTPUT_KUBECONFIG")"

# -----------------------
# Parse CLI arguments using getopts
# -----------------------
while getopts "u:c:k:n:o:h" opt; do
  case $opt in
    u) USER_NAME="$OPTARG" ;;
    c) USER_CERT_FILE="$OPTARG" ;;
    k) USER_KEY_FILE="$OPTARG" ;;
    n) NAMESPACE="$OPTARG" ;;
    o) OUTPUT_KUBECONFIG="$OPTARG" ;;
    h)
      echo "Usage: $0 -u <username> -c <cert-file> -k <key-file> [-n <namespace>] [-o <output-kubeconfig>]"
      exit 0
      ;;
    *)
      echo "Unknown option: $opt"
      echo "Use -h for usage."
      exit 1
      ;;
  esac
done

# -----------------------
# Validate required arguments
# -----------------------
if [[ -z "${USER_NAME:-}" || -z "${USER_CERT_FILE:-}" || -z "${USER_KEY_FILE:-}" ]]; then
  echo "Error: -u <username>, -c <cert-file>, -k <key-file> are required."
  exit 1
fi

if [[ ! -f "$USER_CERT_FILE" ]]; then
  echo "Error: Certificate file '$USER_CERT_FILE' not found!"
  exit 1
fi

if [[ ! -f "$USER_KEY_FILE" ]]; then
  echo "Error: Key file '$USER_KEY_FILE' not found!"
  exit 1
fi

CONTEXT_NAME="${USER_NAME}-context"

# Convert cert and key to base64
CLIENT_CERT=$(base64 -w 0 < "$USER_CERT_FILE")
CLIENT_KEY=$(base64 -w 0 < "$USER_KEY_FILE")

# -----------------------
# Generate kubeconfig YAML
# -----------------------
cat > "$OUTPUT_KUBECONFIG" <<EOF
apiVersion: v1
kind: Config
clusters:
- cluster:
    certificate-authority-data: $CA_DATA
    server: $API_SERVER
  name: $CLUSTER_NAME
contexts:
- context:
    cluster: $CLUSTER_NAME
    namespace: $NAMESPACE
    user: $USER_NAME
  name: $CONTEXT_NAME
current-context: $CONTEXT_NAME
preferences: {}
users:
- name: $USER_NAME
  user:
    client-certificate-data: $CLIENT_CERT
    client-key-data: $CLIENT_KEY
EOF

# Switch context automatically
kubectl config use-context "$CONTEXT_NAME" --kubeconfig="$OUTPUT_KUBECONFIG"

echo "Kubeconfig generated at: $OUTPUT_KUBECONFIG"
echo "Current context set to: $CONTEXT_NAME"
echo "You can now run: kubectl --context=$CONTEXT_NAME get pods -n $NAMESPACE"
