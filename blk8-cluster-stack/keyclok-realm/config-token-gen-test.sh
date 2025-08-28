#!/usr/bin/env bash

# -----------------------------
# OIDC Authorization Code Flow
# -----------------------------

KEYCLOAK_URL="https://172.19.1.148:8443"
REALM="blk8-infra"
CLIENT_ID="blk8s-idp"
CLIENT_SECRET="PZSmghU1u27lVsVJkkVrPLV089LCgUU5"
REDIRECT_URI="http://localhost:8080/callback"   # must be registered in Keycloak client

# Step 1: Build login URL
AUTH_URL="${KEYCLOAK_URL}/realms/${REALM}/protocol/openid-connect/auth?response_type=code&client_id=${CLIENT_ID}&redirect_uri=${REDIRECT_URI}&scope=openid%20profile%20groups"

echo "👉 Open the following URL in your browser and log in:"
echo ""
echo "${AUTH_URL}"
echo ""

# Step 2: After login, Keycloak will redirect to http://localhost:8080/callback?code=XYZ
read -p "Paste the 'code' value from the redirected URL: " AUTH_CODE

# Step 3: Exchange code for token
TOKEN_JSON=$(curl -s -k -X POST \
   "${KEYCLOAK_URL}/realms/${REALM}/protocol/openid-connect/token" \
   -d "grant_type=authorization_code" \
   -d "code=${AUTH_CODE}" \
   -d "redirect_uri=${REDIRECT_URI}" \
   -d "client_id=${CLIENT_ID}" \
   -d "client_secret=${CLIENT_SECRET}")

ACCESS_TOKEN=$(echo "$TOKEN_JSON" | jq -r .access_token)
ID_TOKEN=$(echo "$TOKEN_JSON" | jq -r .id_token)

echo ""
echo "✅ Access Token:"
echo "$ACCESS_TOKEN"
echo ""
echo "✅ ID Token:"
echo "$ID_TOKEN"

# Optional: Decode JWT payload
PAYLOAD=$(echo "$ACCESS_TOKEN" | cut -d "." -f2)
PADDING=$((4 - ${#PAYLOAD} % 4))
if [ $PADDING -lt 4 ]; then
  PAYLOAD="${PAYLOAD}$(printf '=%.0s' $(seq 1 $PADDING))"
fi

echo ""
echo "Decoded Payload:"
echo "$PAYLOAD" | tr '_-' '/+' | base64 -d | jq .
