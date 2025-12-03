### 🧭  Security Review Checklist for Kubernetes Ansible IaC

---
✅ Ansible roles

-  [ ] All sensitive variables encrypted with ansible-vault

-  [ ] All tasks that handle secrets use no_log: true

-  [ ] shell and command modules have safety guards (creates, removes)

-  [ ] No hardcoded passwords or tokens in code

-  [ ] Files/keys deployed with correct permissions (0600 or stricter)

-  [ ] become: true used only where absolutely necessary

✅ Kubernetes setup

-  [ ] API Server secure port enabled (--secure-port=6443)

-  [ ] Admission controllers enabled (e.g., PodSecurity, NodeRestriction)

-  [ ] etcd running with TLS and peer/client certs

-  [ ] Control plane and etcd certificates stored securely via Ansible

-  [ ] Audit logging enabled

-  [ ] Network plugin (Cilium, Calico) with policy enforcement

✅ Monitoring / logging stack (Prometheus, Fluentd, etc.)

-  [ ] TLS enabled for Prometheus/Elasticsearch endpoints

-  [ ] No plaintext credentials in configMaps

-  [ ] Restricted RBAC for service accounts

-  [ ] Resource limits applied 


---
🧱 Update and Restart kube-apiserver
---
---
1. vi /etc/kubernetes/manifests/kube-apiserver.yaml

2. journalctl -u kubelet -f
3. kubectl get pods -n kube-system | grep kube-apiserver
4.  On the master/control-plane node  
    `sudo systemctl restart kubelet`
5. Verify API server 
   kubectl get componentstatuses
   kubectl get pods -n kube-system | grep kube-apiserver
   kubectl cluster-info


🧱CIS Benchmarks
---
---
1.  (KPI) Audit
---

- stat -c %a /etc/kubernetes/manifests/kube-apiserver.yaml [600 ]
- stat -c %U:%G /etc/kubernetes/manifests/kube-apiserver.yaml [root:root]
- stat -c %a /etc/kubernetes/manifests/kube-controller-manager.yaml [600]
- stat -c %U:%G /etc/kubernetes/manifests/kube-controller-manager.yaml [root:root]
- stat -c %a /etc/kubernetes/manifests/kube-scheduler.yaml [600]
- stat -c %U:%G /etc/kubernetes/manifests/kube-scheduler.yaml [root:root]
- stat -c %a /etc/kubernetes/manifests/etcd.yaml [600]
- stat -c %U:%G /etc/kubernetes/manifests/etcd.yaml [root:root]
- stat -c %a /var/lib/etcd [700]
- stat -c %U:%G /var/lib/etcd [root:root]
- stat -c %a /etc/kubernetes/admin.conf [600] -> [644]
- stat -c %a /etc/kubernetes/super-admin.conf [600]
- stat -c %U:%G /etc/kubernetes/admin.conf [root:root]
- stat -c %a /etc/kubernetes/scheduler.conf [600] by Default [640] -> [644]
- stat -c %U:%G /etc/kubernetes/scheduler.conf [root:root]
- stat -c %a /etc/kubernetes/controller-manager.conf [644]
- stat -c %U:%G /etc/kubernetes/controller-manager.conf [root:root]
- ls -laR /etc/kubernetes/pki/ [root:root]
- stat -c '%a' /etc/kubernetes/pki/*.key [600]
- stat -c '%a' /etc/kubernetes/pki/*.crt [644]

- stat -c %a /etc/kubernetes/kubelet.conf [600]-> [644]
- stat -c %U:%G /etc/kubernetes/kubelet.conf [root:root]
- stat -c %a /var/lib/kubelet/config.yaml [600] ->[644]
- stat -c %U:%G /var/lib/kubelet/config.yaml [root:root]

---
 2. kube-apiserver
---
`ps -ef | grep kube-apiserver`

`edit /etc/kubernetes/manifests/kube-apiserver.yaml`
`kube-apiserver \
- --enable-admission-plugins=DenyServiceExternalIPs
- --anonymous-auth=false
-  --token-authfile=<filename> <Need Remove but before removing, need to configure alternate authentication mechanisms>
- --enable-admission-plugins=...,EventRateLimit,...
- --admission-control-config-file=<path/to/configuration/file>
- --enable-admission-plugins # do not set `AlwaysAdmit`
- --enable-admission-plugins=...,AlwaysPullImages,...
- --disable-admission-plugins -> Need to study about it [ServiceAccount, NamespaceLifecycle]
- --enable-admission-plugins=...,NodeRestriction,...
- --profiling=false
- --audit-log-path=/var/log/apiserver/audit.log
- --audit-log-maxage=30
- --audit-log-maxbackup=10
- --audit-log-maxsize=100
- --request-timeout=300s
- --service-account-lookup=true
- --service-account-key-file=<filename [a separate public key]>
- --encryption-provider-config=</path/to/EncryptionConfig/File [related to etcd]> --encryption-provider-config
- --tls-cipher-suites=TLS_AES_128_GCM_SHA256, TLS_AES_256_GCM_SHA384,
  TLS_CHACHA20_POLY1305_SHA256, TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA,
  TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,
  TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA,
  TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,
  TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305,
  TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256,
  TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA, TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,
  TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA, TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384,
  TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305,
  TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305_SHA256.
- --service-account-extend-token-expiration=false [Need to checkout]`



---
3. Kube Control Manager [Page 123]
---
/`etc/kubernetes/manifests/kubecontroller-manager.yaml`
- --terminated-pod-gc-threshold=10 [ or 100 or 1000 ]
- --profiling=false
- --use-service-account-credentials=true
- --service-account-private-key-file=<filename>
- --root-ca-file=<path/to/file>
- --feature-gates=RotateKubeletServerCertificate=true [By Default True, Should not be Disabled ]
- --bind-address=127.0.0.1 [By Default 0.0.0.0]

---
 4. Scheduler
---
`/etc/kubernetes/manifests/kubescheduler.yaml`
- --profiling=false
- --bind-address=127.0.0.1 [By Default 0.0.0.0 ]

---
5. ETCD 
---
`/etc/kubernetes/manifests/etcd.yaml`
  - --client-cert-auth="true"
  - --auto-tls=false
  - --peer-client-cert-auth=true
  - --peer-auto-tls=false

---
6. KUBELET
---
`/etc/kubernetes/kubelet.conf`
- --anonymous-auth=false