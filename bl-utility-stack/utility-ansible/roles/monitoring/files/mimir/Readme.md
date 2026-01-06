

    mimir-stack/
        ├─ docker-compose.yaml
        ├─ mimir/
        │  ├─ config.yaml
        │  └─ data/        ← backend storage (host mounted)
        ├─ prometheus/
        │  └─ prometheus.yml
        └─ grafana/
        └─ provisioning/
        └─ datasources/
        └─ mimir.yml


- Mimir = long-term storage
- Prometheus = short-term buffer + scraper
- Grafana = UI and dashboards

         Prometheus scrapes metrics
        │
        ▼
        Prometheus → remote_write → Mimir
        │
        ▼
        Object store (filesystem)
        │
        ▼
        Grafana → PromQL → Mimir

🧠 Architecture (simple mental model)

    Prometheus  ---> remote_write --->  Mimir (long-term store)
    Grafana ----PromQL queries------->  Mimir


🛡 Notes & Best Practices

✔ filesystem backend is fine for lab/dev  
✔ for production use S3 / GCS / MinIO  
✔ keep scrape_interval ≥ 15s  
✔ enable auth if public  


🧠 When should you use Mimir?

Use Mimir when you need:

✅ multiple Prometheus instances  
✅ long-term retention  
✅ scalable ingestion  
✅ HA metrics  
✅ central aggregation  
✅ multi-tenant isolation  

Typical environments:

- Kubernetes (multi-cluster)

- Large microservices platforms

- Service providers

- Enterprises

- SRE teams


🧠 High-Level Architecture

✅ Mimir running on two different physical hosts in two datacenters (DC-A & DC-B)  
✅ Podman instead of Docker  
✅ Both Mimir nodes forming a single HA cluster  
✅ One Grafana instance querying the cluster as a single datasource  

This is fully supported — Mimir is designed for multi-node, multi-AZ/DC HA.  

Below is a clean reference architecture + ready-to-deploy Podman config.  


🧠 High-Level Architecture

    DC-A (Host A)                       DC-B (Host B)
    ----------------                   ----------------
    Mimir node A                       Mimir node B
    - Distributor                      - Distributor
    - Ingester                         - Ingester
    - Querier                          - Querier
    - Query-frontend                   - Query-frontend
    
    Shared Object Storage  (S3 / MinIO / GCS / etc)
