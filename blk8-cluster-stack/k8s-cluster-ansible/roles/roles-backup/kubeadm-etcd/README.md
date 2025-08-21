etcd-ansible/
├── site-etcd.yml
├── group_vars/
│   └── etcd_cluster.yml
├── roles/
│   └── etcd/
│       ├── defaults/main.yml
│       ├── vars/main.yml
│       ├── tasks/
│       │   ├── precheck.yml
│       │   ├── install.yml
│       │   ├── certs.yml
│       │   ├── configure.yml
│       │   ├── kubeadm.yml
│       │   └── verify.yml
│       ├── handlers/main.yml
│       ├── templates/
│       │   └── etcd-kubeadm.yaml.j2
│       └── files/
│           └── certs/
│               ├── etcd-1.banglalink.net/
│               │   ├── ca.crt
│               │   ├── ca.key                     # if storing root CA (optional if external CA)
│               │   ├── server.crt                 # etcd server TLS cert
│               │   ├── server.key
│               │   ├── peer.crt                   # cert for peer-to-peer communication
│               │   ├── peer.key
│               │   ├── healthcheck-client.crt     # client cert for etcd health checks
│               │   ├── healthcheck-client.key
│               │   ├── admin-etcdctl.crt          # optional: admin cert for etcdctl access
│               │   └── admin-etcdctl.key
│               ├── etcd-2.banglalink.net/
│               │   ├── ca.crt
│               │   ├── ca.key
│               │   ├── server.crt
│               │   ├── server.key
│               │   ├── peer.crt
│               │   ├── peer.key
│               │   ├── healthcheck-client.crt
│               │   ├── healthcheck-client.key
│               │   ├── admin-etcdctl.crt
│               │   └── admin-etcdctl.key
│               └── etcd-3.banglalink.net/
│                   ├── ca.crt
│                   ├── ca.key
│                   ├── server.crt
│                   ├── server.key
│                   ├── peer.crt
│                   ├── peer.key
│                   ├── healthcheck-client.crt
│                   ├── healthcheck-client.key
│                   ├── admin-etcdctl.crt
│                   └── admin-etcdctl.key
└── README.md

### *Note:* ### If your PKI issues one wildcard cert like *.banglalink.net, etcd peer auth usually requires unique node identity in SANs. Best practice is per‑node certs containing DNS=<hostname>, DNS=<fqdn>, and IP=<advertiseAddress>. The role doesn’t generate certs; it consumes the CA‑signed certs you supply.
### *Notes:* ###

- ca.key should only be stored here if you are managing the CA inside Ansible. In a corporate CA setup, you would omit this and only place the signed .crt files.

- admin-etcdctl.crt & .key are optional and meant for operational commands like etcdctl queries.

- This structure makes it easy to loop over hosts in the certs.yml task using inventory_hostname to copy the right certs to each node.