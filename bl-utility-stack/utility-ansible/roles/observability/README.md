Elasticsearch Access Token for Kibana
---

1. Use a dedicated Kibana service account instead of elastic.
---
Elasticsearch 8+ introduces service tokens for Kibana:

    # On one of your Elasticsearch nodes

    bin/elasticsearch-service-tokens create elastic/kibana kibana

    curl -u elastic:<elastic_password> \
    -X POST "https://<es_host>:9200/_security/service/elastic/kibana/credential/token" \
    -H 'Content-Type: application/json'


    curl -u 'elastic:RV025tjHMsT3U22l' \
    -X POST "https://es-cmvolutility01.banglalink.net:9200/_security/service/elastic/kibana/credential/token" \
    -H 'Content-Type: application/json'


    https://es-cmvolutility01.banglalink.net:9200/_cat/indices?v



This will output something like:

    SERVICE_TOKEN elastic/kibana/kibana = AAEAAWVaWMva2liYW5h.....QmZSZ1E0Ml8yQ2poWjd...

2. Update kibana.yml:
---
    # Use the service token
    elasticsearch.serviceAccountToken: "AbCdEfGhIjKlMnOpQrStUvWxYz123456"
    # Remove elastic username/password
    # elasticsearch.username: "elastic"
    # elasticsearch.password: "..."

Reset ElasticSearch Credentials 
---
    /usr/share/elasticsearch/bin/elasticsearch-reset-password -u elastic

🛠 Fix Kibana warnings (optional but recommended)
---
    xpack.security.encryptionKey: "d3f1n3-your-own-long-static-key-32chars"
    xpack.encryptedSavedObjects.encryptionKey: "a-different-32char-static-key"
    xpack.reporting.encryptionKey: "another-static-key"

uYIVnJ/8pfoSCeHB3uw5zFIaVSpY2WBX3f1dC0q5ci0=
okdVE7SacEwkejEHzGBufjE1SDeZJQ3Ex8s5bGDaAgs=
eVDNAP9EXzlzA3M2V0Tdm4h2MdkTmvgJgX81JIzPhFY=

You can generate secure keys:

    openssl rand -base64 32

Then restart Kibana:
    
    podman restart kibana