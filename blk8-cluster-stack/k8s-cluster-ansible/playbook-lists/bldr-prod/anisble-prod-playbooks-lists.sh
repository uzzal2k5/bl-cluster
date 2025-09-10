#Tested Playbook
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/ssh-setup.yml --ask-pass
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/check-connectivity.yml

# -------------------------------------Common PKG-----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/00-common-pkg.yml -t blk-cluster-setup
# ------------------------------------- Common Preparation--------------------------------------------------------------
ansible-playbook   -i inventory/bldr-prod/hosts.yml   playbooks/01-common-preparation.yml -t blk-cluster-setup

# ------------------------------------- Chrony (NTP) -------------------------------------------------------------------
ansible-playbook   -i inventory/bldr-prod/hosts.yml   playbooks/02-chrony-config.yml -t blk-cluster-setup

# -------------------------------------Containerd-----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/03-containerd.yml -t blk-cluster-setup
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/03-containerd.yml -t containerd-install-and-config
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/03-containerd.yml -t containerd-install
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/03-containerd.yml -t containerd-config
# -------------------------------------etcd-----------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/02-setup-etcd.yml -t etcd-install
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/02-setup-etcd.yml -t generate-etcd-ssl-certificate
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/02-setup-etcd.yml -t etcd-config
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/02-setup-etcd.yml -t etcd-install-and-config
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/02-setup-etcd.yml -t etcd-cluster-validate
# -------------------------------------kubernetes pkg-------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/04-kubernetes-pkg.yml -t blk-cluster-setup
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/04-kubernetes-pkg.yml -t install-kubernetes-pkg
# -------------------------------------kubelet config-------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/05-kubelet-config.yml -t blk-cluster-setup
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/05-kubelet-config.yml -t kubelet-config

# -------------------------------------Control Plane LB-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/06-control-plane-lb.yml -t blk-cluster-setup

# -------------------------------------Control Plane (kubeadm init)-----------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/07-control-plane-init.yml -t blk-cluster-setup

# -------------------------------------CNI ( cilium)-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/09-cni-configure.yml -t blk-cluster-setup
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/09-cni-configure.yml -t cni-cilium-deploy
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/09-cni-configure.yml -t cni-cilium-hosts-config
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/00-common-pkg.yml -t cni-cilium-packages

# -------------------------------------Control Plane Join ( )-----------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/control-plane-join.yml -t blk-cluster-setup

# -------------------------------------Worker Join ( )-----------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/08-kube-worker-join.yml -t blk-cluster-setup
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/08-kube-worker-join.yml -t set-node-roles

# -------------------------------------RBAC ( )-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/10-rbac-configure.yml -t blk-cluster-setup

# -------------------------------------CLuster Setup ( )-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/cluster-build.yml -t blk-cluster-setup

# -------------------------------------RESET (kubeadm )-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/99-cleanup.yml


# -------------------------------------NODE Exporter ( )-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/00-node-exporter.yml


# -------------------------------------CIS Permission ( )--------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/cis_file_permissions.yml


# -------------------------------------Firewalld ( )--------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/00-firewall-configure.yml