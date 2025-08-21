✅ Deploy a multi-node ELK cluster with Docker Compose across VMs:
- Elasticsearch cluster with multiple nodes
- One or more Logstash instances
- One Kibana instance
- All nodes communicate over a VM network


🔐 Prerequisites (on all VMs)
- Docker & Docker Compose installed
- VMs can communicate via internal network (same subnet or hostnames)
- Open ports:
    - 9200, 9300 (Elasticsearch)
    - 5601 (Kibana)
    - 5044 (Logstash input)



    elk-stack/
    ├── docker-compose.yaml
    ├── elasticsearch/
    │   └── elasticsearch.yml
    ├── logstash/
    │   └── logstash.conf
    ├── kibana/
    │   └── kibana.yml

    .
    ├── certs/
    │   ├── elasticsearch/
    │   │   ├── es01.crt
    │   │   └── es01.key
    │   ├── logstash/
    │   │   ├── logstash.crt
    │   │   └── logstash.key
    │   └── ca/
    │       └── ca.crt
