
Create api_key

curl -X POST "https://cmvolutility01.banglalink.net:9200/_security/api_key" \
-u "elastic:RV025tjHMsT3U22l" \
-H "Content-Type: application/json" \
-d '{
"name": "es-api-key",
"expiration": "7d",
"role_descriptors": {
"my_custom_role": {
"cluster": ["all"],
"index": [
{
"names": ["*"],
"privileges": ["read", "write"]
}
]
}
}
}' -k






# Use an admin user (elastic) to create the key
curl -X POST "https://cmvolutility01.banglalink.net:9200/_security/api_key" \
-u "elastic:RV025tjHMsT3U22l" \
-H "Content-Type: application/json" \
-d '{
"name": "fluentd_writer",
"role_descriptors": {
"fluentd_role": {
"cluster": ["kubernetes"],
"index": [
{
"names": ["kubernetes-*"],
"privileges": ["write", "create_index"]
}
]
}
}
}'


Help Documents
---
   - https://medium.com/kubernetes-tutorials/cluster-level-logging-in-kubernetes-with-fluentd-e59aa2b6093a