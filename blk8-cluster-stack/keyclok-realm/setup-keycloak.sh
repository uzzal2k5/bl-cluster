#!/bin/bash
# Usage: ./setup-keycloak.sh <KEYCLOAK_USER> <KEYCLOAK_PASSWORD>
# Example: ./setup-keycloak.sh admin admin

KEYCLOAK_USER=$1
KEYCLOAK_PASS=$2
KEYCLOAK_URL="http://localhost:8080"

REALM="k8s-auth"
CLIENT="k8s"

# Login to Keycloak CLI
/opt/keycloak/bin/kcadm.sh config credentials \
  --server $KEYCLOAK_URL \
  --realm master \
  --user $KEYCLOAK_USER \
  --password $KEYCLOAK_PASS

# 1️⃣ Create Realm
/opt/keycloak/bin/kcadm.sh create realms -s realm=$REALM -s enabled=true

# 2️⃣ Create Groups
for group in dev qa prod; do
  /opt/keycloak/bin/kcadm.sh create groups -r $REALM -s name=$group
done

# 3️⃣ Create Users and assign to groups
declare -A USERS
USERS=( ["alice"]="dev" ["bob"]="qa" ["carol"]="prod" )

for user in "${!USERS[@]}"; do
  PASSWORD="Password123!"
  GROUP="${USERS[$user]}"

  # Create user
  /opt/keycloak/bin/kcadm.sh create users -r $REALM \
    -s username=$user -s enabled=true -s emailVerified=true \
    -s email="$user@example.com" \
    -i

  # Set password
  USER_ID=$(/opt/keycloak/bin/kcadm.sh get users -r $REALM -q username=$user --fields id --format csv | tail -n1)
  /opt/keycloak/bin/kcadm.sh set-password -r $REALM --userid $USER_ID --new-password $PASSWORD

  # Assign group
  GROUP_ID=$(/opt/keycloak/bin/kcadm.sh get groups -r $REALM -q search=$GROUP --fields id --format csv | tail -n1)
  /opt/keycloak/bin/kcadm.sh update users/$USER_ID/groups/$GROUP_ID -r $REALM
done

# 4️⃣ Create Client for Kubernetes
/opt/keycloak/bin/kcadm.sh create clients -r $REALM \
  -s clientId=$CLIENT \
  -s enabled=true \
  -s publicClient=true \
  -s directAccessGrantsEnabled=true \
  -s standardFlowEnabled=true

CLIENT_ID=$(/opt/keycloak/bin/kcadm.sh get clients -r $REALM -q clientId=$CLIENT --fields id --format csv | tail -n1)

# 5️⃣ Add Group Mapper to Client (so groups appear in OIDC token)
/opt/keycloak/bin/kcadm.sh create clients/$CLIENT_ID/protocol-mappers/models -r $REALM \
  -s name=groups \
  -s protocol=openid-connect \
  -s protocolMapper=oidc-group-membership-mapper \
  -s "consentRequired=false" \
  -s "config='{"full.path":"false","claim.name":"groups","id.token.claim":"true","access.token.claim":"true"}'"

echo "✅ Keycloak realm '$REALM' setup completed!"
echo "Users: ${!USERS[@]} with groups: ${USERS[@]}"
echo "Client: $CLIENT (OIDC) ready for Kubernetes integration"
