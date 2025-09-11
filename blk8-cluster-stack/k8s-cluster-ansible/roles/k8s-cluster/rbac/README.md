✅ Notes:

        1. Group names (admin, devops, dev, prod, read-only) must exactly match Keycloak group names.
        2. Roles vs ClusterRoles
            - ClusterRole → cluster-wide resources (admin, devops, read-only)
            - Role → namespace-scoped (dev, prod, read-only)
        3. CRUD Mapping
            - get,list,watch → read
            - create,update,patch → write/update
            - delete → delete

# Files
|| KC Groups || K8s RBAC || RBAC YAML || COMMENTS||
|admin|Admin – full cluster CRUD|admin-full-cluster-crud.yml| Full Cluster Access|
|DevOps|DevOps – full CRUD in system namespaces|devops-full-crud-system-namespace.yml| System Namespace Access|
|Dev|Dev – read/write in dev namespace|dev-read-write-dev-namespace.yml| Dev Namespace Access|
|Prod|Prod – read/write in prod namespace|prod-read-write-prod-namespoace.yml| Prod Namespace Access|
|Read-Only|Read-Only – all namespaces except system namespaces|read-only-all-namespace-except-system.yml| view all  except system namespaces|
