#!/bin/bash
set -e

# ----------- User Inputs -------------
KEYCLOAK_URL="https://172.19.1.148:8443"
REALM="blk8-infra"
CLIENT_ID="blk8s-idp"
CLIENT_SECRET="PZSmghU1u27lVsVJkkVrPLV089LCgUU5"

K8S_API_SERVER="https://cmk8devapi.banglalink.net:6443"
K8S_CA_FILE="$HOME/ca.crt"        # Kubernetes cluster CA
KEYCLOAK_CA_FILE="$HOME/keycloak-ca.crt" # Keycloak CA (must exist!)
KUBECONFIG_FILE="$HOME/.kube/config"

CLUSTER_NAME="kubernetes"
USERNAME="mahmud"
CONTEXT_NAME="${USERNAME}@${CLUSTER_NAME}"
# ------------------------------------

# 1️⃣ Encode Kubernetes CA
echo "[1/3] Encoding Kubernetes CA..."
CA_DATA=$(base64 -w0 < "$K8S_CA_FILE")

# 2️⃣ Generate kubeconfig with oidc-login exec plugin
echo "[2/3] Generating kubeconfig with oidc-login..."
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
- name: ${USERNAME}-keycloak
  user:
    exec:
      apiVersion: client.authentication.k8s.io/v1beta1
      command: kubelogin
      args:
        - get-token
        - --oidc-issuer-url=${KEYCLOAK_URL}/realms/${REALM}
        - --oidc-client-id=${CLIENT_ID}
        - --oidc-client-secret=${CLIENT_SECRET}
        - --oidc-extra-scope=groups
        - --certificate-authority=${KEYCLOAK_CA_FILE}
contexts:
- name: ${CONTEXT_NAME}
  context:
    cluster: ${CLUSTER_NAME}
    user: ${USERNAME}-keycloak
current-context: ${CONTEXT_NAME}
EOF

chmod 600 "$KUBECONFIG_FILE"
echo "✅ kubeconfig generated at $KUBECONFIG_FILE"

# 3️⃣ Test access (will trigger browser login)
echo "[3/3] Testing access with kubectl..."
kubectl get pods -A
