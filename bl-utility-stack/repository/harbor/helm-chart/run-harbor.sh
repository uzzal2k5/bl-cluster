#!/usr/bin/env bash
set -euo pipefail

# -----------------------------
# Configuration
# -----------------------------
DEPLOY_SCRIPT="./deploy-and-verify-harbor.sh"
HELM_RELEASE_NAME="harbor-prod"
HELM_NAMESPACE="harbor-system"
HELM_VALUES_FILE="harbor-values.yaml"
HARBOR_HOST="harbor.example.com"  # Replace with your Ingress host
HARBOR_PROTOCOL="https"

# Optional: Harbor API credentials (for login test)
HARBOR_USERNAME="admin"
HARBOR_PASSWORD="ChangeThisPassword"  # Should match your values.yaml

# -----------------------------
# Deploy Harbor
# -----------------------------
if [[ ! -f "$DEPLOY_SCRIPT" ]]; then
  echo "❌ Error: $DEPLOY_SCRIPT not found."
  exit 1
fi

chmod +x "$DEPLOY_SCRIPT"

echo "🚀 Deploying Harbor to namespace: $HELM_NAMESPACE"
HELM_RELEASE_NAME="$HELM_RELEASE_NAME" \
HELM_NAMESPACE="$HELM_NAMESPACE" \
HELM_VALUES_FILE="$HELM_VALUES_FILE" \
"$DEPLOY_SCRIPT"

# -----------------------------
# Wait for Ingress to become available
# -----------------------------
echo "⏳ Waiting for Harbor Ingress to respond at $HARBOR_PROTOCOL://$HARBOR_HOST"
for i in {1..30}; do
  STATUS_CODE=$(curl -k -s -o /dev/null -w "%{http_code}" "$HARBOR_PROTOCOL://$HARBOR_HOST")
  if [[ "$STATUS_CODE" == "200" || "$STATUS_CODE" == "302" ]]; then
    echo "✅ Harbor UI is reachable: HTTP $STATUS_CODE"
    break
  fi
  echo "🔄 Harbor not ready yet (HTTP $STATUS_CODE), retrying in 10s..."
  sleep 10
done

# Final check
if [[ "$STATUS_CODE" != "200" && "$STATUS_CODE" != "302" ]]; then
  echo "❌ Harbor UI is not reachable after waiting. Check your Ingress or DNS."
  exit 1
fi

# -----------------------------
# Optional: Harbor API Login Test
# -----------------------------
echo "🔐 Testing Harbor API login..."
LOGIN_RESPONSE=$(curl -k -s -o /dev/null -w "%{http_code}" \
  -u "$HARBOR_USERNAME:$HARBOR_PASSWORD" \
  "$HARBOR_PROTOCOL://$HARBOR_HOST/api/v2.0/projects")

if [[ "$LOGIN_RESPONSE" == "200" ]]; then
  echo "✅ Harbor API login successful"
else
  echo "❌ Harbor API login failed with HTTP $LOGIN_RESPONSE"
  exit 1
fi

echo "🎉 All Harbor post-deployment tests passed!"
