#!/bin/bash
set -euo pipefail

# ----------- User Inputs -------------
KEYCLOAK_URL="https://172.19.1.148:8443"
REALM="blk8-infra"
CLIENT_ID="blk8s-idp"
CLIENT_SECRET="PZSmghU1u27lVsVJkkVrPLV089LCgUU5"

K8S_API_SERVER="https://cmk8devapi.banglalink.net:6443"
K8S_CA_FILE="$HOME/ca.crt"
KEYCLOAK_CA_FILE="$HOME/keycloak-ca.crt"
KUBECONFIG_FILE="$HOME/.kube/config"

CLUSTER_NAME="kubernetes"
CONTEXT_NAME="ci-client@${CLUSTER_NAME}"
USERNAME="mahmud"
NAMESPACE="dev"
# ------------------------------------
# Prompt for user password securely
read -s -p "Enter Keycloak password for ${USERNAME}: " USER_PASSWORD
echo

# Check required files
for f in "$K8S_CA_FILE" "$KEYCLOAK_CA_FILE"; do
    if [[ ! -f "$f" ]]; then
        echo "❌ Required file $f not found!"
        exit 1
    fi
done

# Encode Kubernetes CA
echo "[1/3] Encoding Kubernetes CA..."
if [[ "$(uname)" == "Darwin" ]]; then
    CA_DATA=$(base64 < "$K8S_CA_FILE" | tr -d '\n')
else
    CA_DATA=$(base64 -w0 < "$K8S_CA_FILE")
fi

# Generate kubeconfig using client credentials flow
echo "[2/3] Generating kubeconfig at $KUBECONFIG_FILE..."
mkdir -p "$(dirname "$KUBECONFIG_FILE")"

cat > "$KUBECONFIG_FILE" <<EOF
apiVersion: v1
kind: Config
clusters:
- name: ${CLUSTER_NAME}
  cluster:
    server: ${K8S_API_SERVER}
    certificate-authority-data: ${CA_DATA}
users:
- name: ${CONTEXT_NAME}
  user:
    exec:
      apiVersion: client.authentication.k8s.io/v1beta1
      command: kubelogin
      args:
        - get-token
        - --oidc-issuer-url=${KEYCLOAK_URL}/realms/${REALM}
        - --oidc-client-id=${CLIENT_ID}
        - --oidc-client-secret=${CLIENT_SECRET}
        - --oidc-username=${USERNAME}
        - --oidc-password-stdin
        - --oidc-extra-scope=groups
        - --certificate-authority=${KEYCLOAK_CA_FILE}
contexts:
- name: ${CONTEXT_NAME}
  context:
    cluster: ${CLUSTER_NAME}
    user: ${CONTEXT_NAME}
    namespace: ${NAMESPACE}
current-context: ${CONTEXT_NAME}
EOF

chmod 600 "$KUBECONFIG_FILE"
echo "✅ kubeconfig generated successfully."

# Function to refresh token and retry kubectl
kubectl_with_retry() {
    local cmd=("$@")
    local retries=2
    local count=0

    until "${cmd[@]}"; do
        ((count++))
        if [[ $count -gt $retries ]]; then
            echo "❌ Command failed after $retries retries."
            return 1
        fi
        echo "⚠️ Access token expired. Refreshing token..."
        kubelogin get-token \
            --oidc-issuer-url="${KEYCLOAK_URL}/realms/${REALM}" \
            --oidc-client-id="${CLIENT_ID}" \
            --oidc-client-secret="${CLIENT_SECRET}" \
            --oidc-username="${USERNAME}" \
            --oidc-password-stdin \
            --oidc-extra-scope=groups \
            --certificate-authority="${KEYCLOAK_CA_FILE}" > /dev/null
        sleep 1
    done
}

# Test access
echo "[3/3] Testing access with kubectl..."
kubectl_with_retry kubectl get pods -n "$NAMESPACE"

echo "✅ kubectl access verified successfully."
