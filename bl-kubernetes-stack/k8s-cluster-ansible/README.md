

**✅ Ansible Configuration [`ansible.cfg`]**

This configuration is optimized for:

- **Project-level logging** (`log_path`)

- **Key-based SSH connections** (`remote_user`, `timeout`, `host_key_checking=False`)

- **Cleaner playbook runs** (`stdout_callback=yaml`, `deprecation_warnings=False`)

- **Faster execution by disabling automatic facts** (`gathering=explicit`)

- **Vault automation** (`vault_password_file`)

**✅ Project Structure [ `Banglalink`]**  

        k8s-cluster-ansible/
        ├── ansible.cfg
        ├── inventory/
        │   └── cmdr-tes/
        │   └── cmdr-dev/      
        │   └── cmdr-prod/
        │       ├── hosts.yaml           # Inventory file with groups like etcd, masters, workers
        │       └── group_vars/
        │            └── all/
        │                ├── all.yaml    # Global Variables for All hosts in <env_name>
        │                ├── vault.yml   # Password Hash <Encrypted > stores here
        │                └── README.md
        │ 
        ├── roles/
        │   ├── argocd/                  # [argocd ] deploy argocd application into k8s cluster. Service expose to NodePort 30007
        │   ├── cleanup/                 # [cleanup] role to wipe out everything in the cluster as well as node related to k8s cluster
        │   ├── cluster-user/            # [cluster-user ] role to create a user [Optional]
        │   ├── etcd/                    # [etcd ] roles to configure external etcd cluster. [ This role is not used here. Internal etcd used here to configure k8s cluster ]
        │   ├── audits-configuration/    # [audits-configuration ] not implemented yet
        │   ├── k8s-cluster/             # Roles for k8s  Cluster Configuration [Require packages, configuration, init and join ocontrol plane &  worker node]
        │   │   ├── chrony/
        │   │   ├── cis-file-permissions/
        │   │   ├── cni/
        │   │   │   └── cilium/
        │   │   ├── common/
        │   │   │   ├── pkg/
        │   │   │   └── preparation/
        │   │   ├── containerd/
        │   │   ├── control-plane-lb/
        │   │   │   └── haproxy/
        │   │   ├── dashboard/
        │   │   ├── firewall/
        │   │   ├── ingreass-controller/
        │   │   ├── kubeadm/
        │   │   │   ├── control-plane-join/
        │   │   │   ├── kubeadm-init/
        │   │   │   └── worker-join/
        │   │   ├── kubelet-config/
        │   │   ├── kubernetes-pkg/
        │   │   ├── timezone/
        │   │   ├── worker-drain/
        │   │   └── worker-label/
        │   │
        │   ├── k8s-dashboard/           # Namspaced specific dashboard [for individula stack holder like apihub, platform etc.]
        │   ├── kyverno/                 # [kyverno] is rbac policy management and controlling module
        │   ├── monitoring/              # Configure Monitoreing Tools kits
        │   │   ├── cadvisor/            # [cAdvisor ] configure to monitor kubernetes Resources status [prometheus/grafana]
        │   │   ├── cert-exporter/       # [cert-exporter ] configure to monitor kubernetes certificate using [prometheus/grafana]
        │   │   ├── kube-state-metrics/  # [kube-state-metrics (ksm) ] configure to monitor kubernetes Resources via [prometheus/grafana]
        │   │   ├── logging/
        │   │   │   ├── loki/            # [loki ] Not used here. Loki is deploed on utility Stack. part of utility Stack 
        │   │   │   └── promtail/        # [promtail ] deploy promtail. Depends onl loki [loki url]
        │   │   └── node-exporter/       # [node-exporter ] configure to monitor kubernetes infrastructure status via [prometheus/grafana]
        │   ├── rbac/
        │   │   ├── k8s-native/          # Set k8s native rbac configuration. This rbac is use to provide user access without keycloak 
        │   │   ├── keycloak/            # [rbac/kycloak ] is absolute[ Not use ], Instead of ,  [ koeycloak-rbac ] is used 
        │   │   └── keycloak-rbac/       
        │   │         ├── cluster-admin/ # [kycloak-rbac/cluster-admin ] setup cluster-admin rolebind with keycloak group
        │   │         └── read-write/    # [kycloak-rbac/read-write ] provide namespaces based read-write access to keycloak group
        │   ├── reboot/                  # Reboot All Hosts [Control Plane, Worker, CPLB ], It will Seek Credentials [id_pass] 
        │   ├── reset/ 
        │   │    └── cilium              # Reset [ Cilium ] Configuration
        ├── playbooks/
        │   ├── ansible-user/
        │   ├── cicd/
        │   ├── cleanup/
        │   ├── custom-policy/
        │   ├── k8s-cluster/
        │   ├── k8s-dashboard/
        │   ├── monitoring/
        │   ├── rbac/
        │   ├── reboot/
        │   ├── reset/
        │   ├── ssh/
        │   ├── test/
        │   └── cluster-build.yml
        ├── playbook-lists/                       # Static files (e.g., scripts, configs)
            ├── cmdr-dev/                   # Jinja2 templates
            ├── cmdr-prod/                  # Global group vars fallback
        │   └── cmdr-test/
        ├── host_vars/                   # Per-host specific vars (optional)
        ├── requirements.yml             # Role dependencies (Galaxy or Git)
        └── playbook.yaml



### 💡 Tips:
    - Replace ubuntu in ansible_user with your actual SSH username.

    - Update control_plane_endpoint with your load balancer or virtual IP if using HA.

    - pod_network_cidr should match your CNI plugin (e.g., Calico or Flannel).

    - If you're using kubespray, it will override some of these with its own vars.



        k8s-cluster-ansible/
        ├── inventory/
        │   └── bldr/
        │       ├── hosts.yaml
        │       └── group_vars/
        │           └── etcd.yaml
        ├── playbooks/
        │   └── src/
        │       └── etcd-source.yml
                └── control-plane-source.yml
        ├── roles/
        │   ├── common/
        │   ├── certs/
        │   ├── networking/
        │   ├── loadbalancer/
        │   └── src/
        │       └── etcd_source/
        │       │    ├── defaults/
        │       │    │   └── main.yml
        │       │    ├── files/
        │       │    │   └── install-deps.sh  # optional
        │       │    ├── tasks/
        │       │    │   └── main.yml
        │       │    └── templates/
        │       │        └── etcd.service.j2
                └── k8s_control_plane_source/
                │           ├── defaults/
                │           │   └── main.yml
                │           ├── files/
                │           │   └── install-deps.sh  # optional
                │           ├── tasks/
                │           │   └── main.yml
                │           └── templates/
                │               └── kube-apiserver.yaml.j2
                                └── kube-controller-manager.yaml.j2
                                └── kube-scheduler.yaml.j2


## Steps to follow -
    - create  cluster user
    - server preparation - all
    - common packages installation
    - install containerd
    - chrony ( Server Time sync)
    - install kubernete pkg
    - generate certificates
    - install etcd {control plane server or etcd server}
    - configure kube-master (api,scheduler)
    - Configure Control Plane LB
    - configure kube-worker
    - configure CNI- cilium
    - Configure RBAC
    - Configure Kube Access (Remote Access)
    - Install and configure Node-exporter



<!-- Prompts -->
I have a system user "shafiq" which have no sudo permission to root.
I have another user "blkadmin" which able to do sudo to root using command
"sudo su - blkadmin " . shafiq able to sudo to blkadmin user using "sudo su  - blkadmin" but not to root. and blkadmin ab le to do sudo to root using "sudo su -"
I want to use shafiq as a remote_user and blkadmin as a deployment or configuration or installation user. Where previlege need, blkadmin will be become user as in the playbook have set become: yes. Explain with example in details

Now I want a ansible playbook and ansible
configuration details, so that I able to do passwordless ssh using "shafiq"
and then for sudoer permission , want to use blkadmin. Explain details point to point


Resolve NotReady Status[Node]
---
    sudo systemctl status kubelet
    sudo systemctl restart kubelet
    kubectl describe node cmvolk8devmaster02 | grep Taints
        Taints:             node.kubernetes.io/unreachable:NoExecute
    
    kubectl logs -n kube-system kube-apiserver-cmvolk8devmaster02.banglalink.net
    kubectl logs -n kube-system etcd-cmvolk8devmaster02.banglalink.net
    kubectl taint nodes cmvolk8devmaster02.banglalink.net  node.kubernetes.io/unreachable:NoExecute-



Best Practice
---
        
    chmod 600 .vault_pass.txt
    # .gitignore
    grep -qxF '.vault_pass.txt' .gitignore || echo '.vault_pass.txt' >> .gitignore
    
    # Vault Password Encryption
    ansible-vault encrypt group_vars/all/vault.yml
    ansible-vault encrypt sudo_file
