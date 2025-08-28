# kube-apiserver update
--oidc-issuer-url=https://172.19.1.148:8443/realms/blk8-infra
--oidc-client-id=blk8s-idp
--oidc-username-claim=preferred_username
--oidc-groups-claim=groups


TOKEN=$(curl -s \
  -d "client_id=blk8s-idp" \
  -d "client_secret=PZSmghU1u27lVsVJkkVrPLV089LCgUU5" \
  -d "username=mahmud" \
  -d "password=mahmud" \
  -d "grant_type=password" \
  "https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token" | jq -r .access_token)



TOKEN=$(curl -s -X POST \
   "https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token" \
  -d "client_id=blk8s-idp" \
  -d "username=mahmud" \
  -d "password=mahmud" \
  -d "grant_type=password" \
   | jq -r .access_token)

echo $TOKEN | cut -d. -f2 | base64 -d 2>/dev/null | jq .

https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token" \
  -d "client_id=blk8s-idp" \
  -d "client_secret=PZSmghU1u27lVsVJkkVrPLV089LCgUU5" \
  -d "username=shafiq" \
  -d "password=shafiq" \
  -d "grant_type=password"



curl -s -X POST "https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token" \
  -d "client_id=blk8s-idp" \
  -d "client_secret=PZSmghU1u27lVsVJkkVrPLV089LCgUU5" \
  -d "username=mahmud" \
  -d "password=mahmud" \
  -d "grant_type=password"

curl -k -X POST "https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "client_id=blk8s-idp" \
  -d "client_secret=PZSmghU1u27lVsVJkkVrPLV089LCgUU5" \
  -d "grant_type=client_credentials"


curl -k -X POST "https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "client_id=blk8s-idp" \
  -d "client_secret=PZSmghU1u27lVsVJkkVrPLV089LCgUU5" \
  -d "username=shafiq" \
  -d "password=shafiq" \
  -d "grant_type=password"



#==================================
#!/bin/bash
# Test Keycloak authentication with Kubernetes

# --- CONFIG ---
KEYCLOAK_URL="https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token"
CLIENT_ID="blk8s-idp"
CLIENT_SECRET="PZSmghU1u27lVsVJkkVrPLV089LCgUU5"
USERNAME="shafiq"
PASSWORD="shafiq"
KUBE_API="https://cmk8devapi.banglalink.net:6443"
# Example kubectl command
KUBE_CMD="kubectl --server=$KUBE_API --insecure-skip-tls-verify get pods -A"

# --- FETCH TOKEN ---
echo "[INFO] Requesting token from Keycloak..."
TOKEN=$(curl -s -X POST "$KEYCLOAK_URL" \
  -d "client_id=$CLIENT_ID" \
  -d "client_secret=$CLIENT_SECRET" \
  -d "username=$USERNAME" \
  -d "password=$PASSWORD" \
  -d "grant_type=password" | jq -r .access_token)

if [[ -z "$TOKEN" || "$TOKEN" == "null" ]]; then
  echo "[ERROR] Failed to fetch token. Check credentials/config."
  exit 1
fi

echo "[INFO] Successfully retrieved token."

# --- RUN KUBECTL ---
echo "[INFO] Running kubectl with Keycloak token..."
$KUBE_CMD --token="$TOKEN"
