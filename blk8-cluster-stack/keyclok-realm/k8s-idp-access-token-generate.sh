#!/bin/bash
# ---------------------------------
# Keycloak + Kubernetes Integration
# Usage: ./script.sh --user=<username> --password=<password>
# ---------------------------------

# --- CONFIG ---
KEYCLOAK_URL="https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token"
CLIENT_ID="blk8s-idp"
CLIENT_SECRET="PZSmghU1u27lVsVJkkVrPLV089LCgUU5"
KUBE_API="https://cmk8devapi.banglalink.net:6443"

# Example kubectl command
KUBE_CMD="kubectl --server=$KUBE_API --insecure-skip-tls-verify get pods --all-namespaces"

# --- PARSE ARGUMENTS ---
for arg in "$@"; do
  case $arg in
    --user=*)
      USERNAME="${arg#*=}"
      shift
      ;;
    --password=*)
      PASSWORD="${arg#*=}"
      shift
      ;;
    *)
      echo "[ERROR] Unknown argument: $arg"
      exit 1
      ;;
  esac
done

# --- INPUT VALIDATION ---
if [[ -z "$USERNAME" || -z "$PASSWORD" ]]; then
  echo "Usage: $0 --user=<username> --password=<password>"
  exit 1
fi

# --- FETCH TOKEN ---
echo "[INFO] Requesting token from Keycloak for user: $USERNAME"
TOKEN=$(curl -s -k -X POST "$KEYCLOAK_URL" \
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
# --- PRINT TOKEN ----
echo " Access Token: $TOKEN"
# --- RUN KUBECTL ---
echo "[INFO] Running kubectl with Keycloak token..."
$KUBE_CMD --token="$TOKEN"
