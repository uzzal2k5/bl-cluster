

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
        │   └── bldr/
        │       ├── hosts.yaml           # Inventory file with groups like etcd, masters, workers
        │       └── group_vars/
        │           ├── all.yaml         # Variables common to all hosts
        │           ├── kube_control_plane.yaml
        │           ├── kube_node.yaml
        │           └── etcd.yaml
        ├── roles/
        │   ├── common/                  # System setup: firewalls, time sync, etc.
        │   │   ├── tasks/
        │   │   ├── handlers/
        │   │   └── templates/
        │   ├── etcd/                    # etcd installation/configuration
        │   ├── kubernetes_master/       # Control plane setup
        │   ├── kubernetes_node/         # Worker node setup
        │   ├── networking/              # Calico/Flannel configuration
        │   ├── loadbalancer/            # HAProxy or Keepalived role
        │   └── certs/                   # TLS, kubeconfigs, cert-manager if needed
        ├── playbooks/
        │   ├── 01-prepare-nodes.yaml
        │   ├── 02-setup-etcd.yaml
        │   ├── 03-setup-masters.yaml
        │   ├── 04-setup-workers.yaml
        │   ├── 05-configure-networking.yaml
        │   └── 99-cleanup.yaml
        ├── files/                       # Static files (e.g., scripts, configs)
        ├── templates/                   # Jinja2 templates
        ├── group_vars/                 # Global group vars fallback
        │   └── all.yaml
        ├── host_vars/                  # Per-host specific vars (optional)
        ├── requirements.yml            # Role dependencies (Galaxy or Git)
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