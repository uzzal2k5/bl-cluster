
k8s native rbac configuration will configure 
---
- Role for the user [read-write, read-only]
- Bind Role to read-write, read-only
- Create Cluster admin Role bind [if set true]
- Generate kubeconfig for the user
  - Generate key
  - Generate csr
  - Generate Crt
  
- Kubeconfig file location will be the control plane node [**first node**] under
            
      $HOME/k8s-config/kubeconfigs/<user>

 1. Copy <user>.conf file from k8s-config to local machine
 2. Use Context : `kubectl config use-context <user-context>`