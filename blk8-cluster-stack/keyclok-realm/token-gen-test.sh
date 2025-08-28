TOKEN=$(curl -s -k -X POST \
   "https://172.19.1.148:8443/realms/blk8-infra/protocol/openid-connect/token" \
  -d "client_id=blk8s-idp" \
  -d "client_secret=PZSmghU1u27lVsVJkkVrPLV089LCgUU5" \
  -d "username=mahmud" \
  -d "password=mahmud" \
  -d "grant_type=password" \
   | jq -r .access_token)

# Extract payload (2nd part of JWT)
PAYLOAD=$(echo "$TOKEN" | cut -d "." -f2)
echo "Payload: $PAYLOAD"
# Fix Base64 URL encoding: replace '-' -> '+', '_' -> '/' and pad with '='
PADDING=$((4 - ${#PAYLOAD} % 4))
if [ $PADDING -lt 4 ]; then
  PAYLOAD="${PAYLOAD}$(printf '=%.0s' $(seq 1 $PADDING))"
fi
echo "Token: $TOKEN"
echo "$PAYLOAD" | tr '_-' '/+' | base64 -d | jq .





./kubectl --server=https://cmk8devapi.banglalink.net:6443 \
        --certificate-authority=./certs/ca.crt \
        --token="eyJhbGciOiJSUzI1NiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICI3SHdPU0JPdVcyelJjYXc0V0xqblpsQ3hpc0JJcG9HSnBOWGF0T1BxMDg0In0.eyJleHAiOjE3NTYyNzk1MDgsImlhdCI6MTc1NjI3OTIwOCwianRpIjoiNmE5M2JhYzQtNmU0Yi00MGM3LTllODEtZTBkMjlmZGM2YWU5IiwiaXNzIjoiaHR0cHM6Ly8xNzIuMTkuMS4xNDg6ODQ0My9yZWFsbXMvYmxrOC1pbmZyYSIsImF1ZCI6ImFjY291bnQiLCJ0eXAiOiJCZWFyZXIiLCJhenAiOiJibGs4cy1pZHAiLCJzaWQiOiI0OTU5NTE4Zi0xYzAzLTRiMzItYWFkYy01YmIyYzIwNzk5MWEiLCJhbGxvd2VkLW9yaWdpbnMiOlsiLyoiXSwicmVhbG1fYWNjZXNzIjp7InJvbGVzIjpbIms4cy1kZXYtcm9sZXMiLCJkZWZhdWx0LXJvbGVzLWJsazgtaW5mcmEiLCJvZmZsaW5lX2FjY2VzcyIsInVtYV9hdXRob3JpemF0aW9uIl19LCJyZXNvdXJjZV9hY2Nlc3MiOnsiYWNjb3VudCI6eyJyb2xlcyI6WyJtYW5hZ2UtYWNjb3VudCIsIm1hbmFnZS1hY2NvdW50LWxpbmtzIiwidmlldy1wcm9maWxlIl19fSwic2NvcGUiOiJwcm9maWxlIGdyb3VwcyIsIm5hbWUiOiJNZCBNYWhtdWR1bCAgSGFzYW4iLCJncm91cHMiOlsiZGV2Il0sInByZWZlcnJlZF91c2VybmFtZSI6Im1haG11ZCIsImdpdmVuX25hbWUiOiJNZCBNYWhtdWR1bCAiLCJmYW1pbHlfbmFtZSI6Ikhhc2FuIn0.pHW5j7XXnh9_uTGmfitYCOWKv2lbjQWtCUFFJY016Dc_0POCLOb0cvUD3L_fE50OUFUutiEb60_TG_2F2IMmE9ku0or1wFSS8LrZkycLmLlwhpFLLysVa5HYPKbcYEVFVYvfxuCRdK2lfyOnTeVaL9fh-KOXWiyukzf4iWlBb0rKg9170ner8XAV92Ysg2XhFZCc0VH_dE03JU1hN-_bWQaC55LIYQ8sxS7zmJDI8YLjL6vspbzn13CjR0hVv4m2DBiOJLSHzrLc0vvFbOkneO3EIuv0B5okY1dD_QnWaB6ZqmybttUHecX0EibTUtxWtsCb8Ptba8Yo50_YGzXEdA" get pods -A