curl -k -X POST "https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "client_id=blk8s-idp" \
  -d "client_secret=PZSmghU1u27lVsVJkkVrPLV089LCgUU5" \
  -d "username=mahmud" \
  -d "password=mahmud" \
  -d "grant_type=password"


kubelogin get-token \
  --oidc-issuer-url=https://172.19.1.148:8443/realms/blk8-infra \
  --oidc-client-id=blk8s-idp \
  --oidc-username=mahmud \
  --oidc-password-stdin

curl -s -k POST \
  -d "client_id=blk8s-idp" \
  -d "client_secret=KDwqiay8MvOdf129MEn4RSTO6O4OX9hK" \
  -d "username=mahmud" \
  -d "password=mahmud" \
  -d "grant_type=password" \
  "https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token"


TOKEN=$(curl -s -k -X POST \
   "https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token" \
  -d "client_id=blk8s-idp" \
  -d "client_secret=KDwqiay8MvOdf129MEn4RSTO6O4OX9hK" \
  -d "username=mahmud" \
  -d "password=mahmud" \
  -d "grant_type=password" \
   | jq -r .access_token)

echo $TOKEN | cut -d. -f2 | base64 -d 2>/dev/null | jq .


curl -s -k -X POST \
  --cert /path/to/client.crt \
  --key /path/to/client.key \
  "https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token" \
  -d "grant_type=client_credentials" \
  -d "client_id=blk8s-idp"

{
  "access_token":"eyJhbGciOiJSUzI1NiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICI3SHdPU0JPdVcyelJjYXc0V0xqblpsQ3hpc0JJcG9HSnBOWGF0T1BxMDg0In0.eyJleHAiOjE3NTYyNzU1NjgsImlhdCI6MTc1NjI3NTI2OCwianRpIjoiOWIzYWY4ZTQtYTBmYy00NTE5LThlNWQtYmQ2NDM3YzhlYjZhIiwiaXNzIjoiaHR0cHM6Ly8xNzIuMTkuMS4xNDg6ODQ0My9yZWFsbXMvYmxrOC1pbmZyYSIsImF1ZCI6ImFjY291bnQiLCJ0eXAiOiJCZWFyZXIiLCJhenAiOiJibGs4cy1pZHAiLCJzaWQiOiIwYzJjOTcwYy1jNTQ1LTQzZTUtYWRmMy1hZGNlNTcyOTEzMjciLCJhbGxvd2VkLW9yaWdpbnMiOlsiLyoiXSwicmVhbG1fYWNjZXNzIjp7InJvbGVzIjpbIms4cy1kZXYtcm9sZXMiLCJkZWZhdWx0LXJvbGVzLWJsazgtaW5mcmEiLCJvZmZsaW5lX2FjY2VzcyIsInVtYV9hdXRob3JpemF0aW9uIl19LCJyZXNvdXJjZV9hY2Nlc3MiOnsiYWNjb3VudCI6eyJyb2xlcyI6WyJtYW5hZ2UtYWNjb3VudCIsIm1hbmFnZS1hY2NvdW50LWxpbmtzIiwidmlldy1wcm9maWxlIl19fSwic2NvcGUiOiJwcm9maWxlIGdyb3VwcyIsIm5hbWUiOiJNZCBNYWhtdWR1bCAgSGFzYW4iLCJncm91cHMiOlsiZGV2Il0sInByZWZlcnJlZF91c2VybmFtZSI6Im1haG11ZCIsImdpdmVuX25hbWUiOiJNZCBNYWhtdWR1bCAiLCJmYW1pbHlfbmFtZSI6Ikhhc2FuIn0.p9sajEVFVF8GWUhjMfzzcg5DQybQbOsXwqyVBR7OaRJQ1at6jzmjTfWzBtlwuU0kwvifaRGJpZ7eM-luZ-t1JNn1p-S4PWBU_sIBYB7RdEXYSvITNd_E82czjJVFg20hDqzf7mkwQq2lCFTIrD5Y3hzTl3bdsEHKw0xjx45SKZAYiDFId_PNmXN7cVXa7SCfJg8qwokqWbFQLWOp6gNW8miE0m_ZVAvZlIufkWUPaMssq4xhL-bFBYeoR9cFtqh3G2uFmlC41vF_kTi4bmkrnMnH7LqsuwDTFQiXp22X1A5cGC1kylr6usrv52Cb7p1ZzFuzQbkbHvKy6LrEld7alQ",
  "expires_in":300,
  "refresh_expires_in":1800,
  "refresh_token":"eyJhbGciOiJIUzUxMiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICIxYTBmNGE1Zi00M2IzLTQxYWUtOTM5Ni00MGNjMTEwNjZkM2YifQ.eyJleHAiOjE3NTYyNzcwNjgsImlhdCI6MTc1NjI3NTI2OCwianRpIjoiMzQxMWRjMzgtYWYwNC00NjE0LWFhNDgtM2E3YmI1OGVmMzVhIiwiaXNzIjoiaHR0cHM6Ly8xNzIuMTkuMS4xNDg6ODQ0My9yZWFsbXMvYmxrOC1pbmZyYSIsImF1ZCI6Imh0dHBzOi8vMTcyLjE5LjEuMTQ4Ojg0NDMvcmVhbG1zL2JsazgtaW5mcmEiLCJ0eXAiOiJSZWZyZXNoIiwiYXpwIjoiYmxrOHMtaWRwIiwic2lkIjoiMGMyYzk3MGMtYzU0NS00M2U1LWFkZjMtYWRjZTU3MjkxMzI3Iiwic2NvcGUiOiJwcm9maWxlIHdlYi1vcmlnaW5zIHJvbGVzIGdyb3VwcyJ9.zLQRDdfuemAtcwpBt4yyf0of4SxZ-7uJm7xSUp1QvDjjWI5SChIrIrNyYbMjlMkcVESOKS8TB5tyLdjv1TUY6Q",
  "token_type":"Bearer",
  "not-before-policy":0,
  "session_state":"0c2c970c-c545-43e5-adf3-adce57291327",
  "scope":"profile groups"
  }


  TOKEN=<paste-token-from-keycloak>

  kubectl get pods -A \
    --server=https://<k8s-api-server>:6443 \
    --certificate-authority=<k8s-ca.crt> \
    --token=$TOKEN
