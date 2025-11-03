Runtime
---
- **Containerd:** https://kubernetes.io/docs/setup/production-environment/container-runtimes/
    
Ansible ( IaC )
---
    - bl-cluster
      - bl-utility-stack
      - blk-kubernetes-stack
      - CodeTest


Official Documents
---

- https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/setup-ha-etcd-with-kubeadm/
- https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/
- https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/high-availability/



Client [ Packages ] Requirements
---

    kubectl 
    kubelogin
    oidc-login
    sshpass
    rsync

(Rollout / Restart daemonset)
---
    kubectl rollout restart daemonset promtail -n monitoring

Port-FOrward
---
    kubectl -n monitoring port-forward <pod_name> 9080:9080