Design RBAC policy for keyclock users access to kubernetes cluster where user groups are following -

admin -> should have all over cluster access [read, write, update , delete] - CRUD
devops -> should have access to namespaces [kube-system, monitoring,cilium-secrets, kube-public, kube-node-lease]
dev -> should have access only specific name space [dev] - read , write
prod -> shopuld have access only [ prod] namespace [read, write]
read-only -> should have aceess to all namespcae except [ kube-system, monitoring,cilium-secrets, kube-public, kube-node-lease ]

Where keyclock groups are - admin, devops, dev, prod, read-only




