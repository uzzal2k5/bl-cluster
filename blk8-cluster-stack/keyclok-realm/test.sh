TOKEN=$(curl -s -X POST "http://<keycloak-host>:8080/realms/k8s-auth/protocol/openid-connect/token" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=alice" \
  -d "password=Password123!" \
  -d "grant_type=password" \
  -d "client_id=k8s" | jq -r .access_token)

kubectl --token=$TOKEN get pods
