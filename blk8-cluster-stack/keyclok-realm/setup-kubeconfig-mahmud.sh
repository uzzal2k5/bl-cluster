#!/bin/bash
set -e

# ----------- User Inputs -------------
KEYCLOAK_URL="https://172.19.1.148:8443"
REALM="blk8-infra"
CLIENT_ID="blk8s-idp"
CLIENT_SECRET="KDwqiay8MvOdf129MEn4RSTO6O4OX9hK"
USERNAME="mahmud"
PASSWORD="mahmud"
K8S_API_SERVER="https://cmk8devapi.banglalink.net:6443"
K8S_CA_FILE="$HOME/ca.crt"
KUBECONFIG_FILE="$HOME/.kube/config"
CLUSTER_NAME="kubernetes"
CONTEXT_NAME="mahmud@$CLUSTER_NAME"
# ------------------------------------

# 1️⃣ Request Keycloak access token
echo "[1/4] Requesting Keycloak token..."
ACCESS_TOKEN=$(curl -s -k -X POST \
  "$KEYCLOAK_URL/realms/$REALM/protocol/openid-connect/token" \
  -d "client_id=$CLIENT_ID" \
  -d "client_secret=$CLIENT_SECRET" \
  -d "username=$USERNAME" \
  -d "password=$PASSWORD" \
  -d "grant_type=password" | jq -r .access_token)

if [ -z "$ACCESS_TOKEN" ]; then
  echo "Failed to obtain token. Check credentials."
  exit 1
fi
echo "Token obtained successfully."

# 2️⃣ Generate Base64-encoded CA for self-contained kubeconfig
echo "[2/4] Encoding Kubernetes CA..."
CA_DATA=$(base64 -w0 < "$K8S_CA_FILE")

# 3️⃣ Generate ~/.kube/config
echo "[3/4] Generating kubeconfig..."
mkdir -p $(dirname "$KUBECONFIG_FILE")

cat > "$KUBECONFIG_FILE" <<EOF
apiVersion: v1
kind: Config
clusters:
- name: $CLUSTER_NAME
  cluster:
    server: $K8S_API_SERVER
    certificate-authority-data: $CA_DATA
users:
- name: $USERNAME-keycloak
  user:
    #token: $ACCESS_TOKEN
    exec:
      apiVersion: client.authentication.k8s.io/v1beta1
      command: kubectl-oidc-login
      args:
        - "get-token"
        - "--oidc-issuer-url=${KEYCLOAK_URL}/realms/blk8-infra"
        - "--oidc-client-id=blk8s-idp"
        - --insecure-skip-tls-verify
      env: []
contexts:
- name: $CONTEXT_NAME
  context:
    cluster: $CLUSTER_NAME
    user: $USERNAME-keycloak
    namespace: dev
current-context: $CONTEXT_NAME
EOF

chmod 600 "$KUBECONFIG_FILE"
echo "kubeconfig generated at $KUBECONFIG_FILE"

# 4️⃣ Validate token claims
echo "[4/4] Decoding token to verify username and groups..."
PAYLOAD=$(echo "$ACCESS_TOKEN" | cut -d "." -f2)

# Fix Base64 URL encoding
PADDING=$((4 - ${#PAYLOAD} % 4))
if [ $PADDING -lt 4 ]; then
  PAYLOAD="${PAYLOAD}$(printf '=%.0s' $(seq 1 $PADDING))"
fi

echo "$PAYLOAD" | tr '_-' '/+' | base64 -d | jq '{preferred_username, groups, iss, aud}'

# 5️⃣ Test access with kubectl
echo "[✅] Testing access with kubectl get pods -A..."
kubectl get pods -A
