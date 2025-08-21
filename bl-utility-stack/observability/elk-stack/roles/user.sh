# Option1:
bin/elasticsearch-users useradd alice -p 'StrongPassword' -r kibana_admin

#Option2
curl -u elastic:your_secure_password -X POST "https://es01:9200/_security/user/alice" \
-H "Content-Type: application/json" -d '{
  "password": "StrongPassword",
  "roles": ["kibana_admin"],
  "full_name": "Alice",
  "email": "alice@example.com"
}'


curl -k -u elastic:changeme https://localhost:9200/_security/user/kibana_admin \
  -H "Content-Type: application/json" \
  -d '{
    "password": "securepass123",
    "roles": ["kibana_admin"],
    "full_name": "Kibana Admin"
  }'


#Role Control Access

curl -u elastic:your_secure_password -X POST "https://es01:9200/_security/role/logs_reader" \
-H "Content-Type: application/json" -d '{
  "cluster": [],
  "indices": [
    {
      "names": ["logs-*"],
      "privileges": ["read", "view_index_metadata"]
    }
  ]
}'

