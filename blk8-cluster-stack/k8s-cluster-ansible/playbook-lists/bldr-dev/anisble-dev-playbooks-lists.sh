#!/usr/bin/env bash
# Packages:
brew install hudochenkov/sshpass/sshpass

# Encrypt it with Vault:
ansible-vault encrypt group_vars/all/vault.yml
ansible-vault decrypt group_vars/all/vault.yml
ansible-playbook -i inventory/bldr-test/hosts.yml playbooks/ansiuser/create-ansiuser.yml --ask-vault-pass
ansible all -i inventory/bldr-test/hosts.yml -m ping --vault-password-file .vault_pass.txt


#---------------INITIAL---------------
ansible all -i inventory/bldr-test/hosts.yml -m ping
ansible all -i inventory/test/hosts.yml -m ping
ansible-playbook -i inventory/bldr-test/hosts.yml playbooks/check-connectivity.yml
#ansible-playbook   -i inventory/bldr-test/hosts.yml   playbooks/ansible_user/create-cluster-user.yml

#Common Utilities & Pkg
1. ansible-playbook   -i inventory/bldr-dev/hosts.yml   playbooks/common.yml
ansible-playbook   -i inventory/test/hosts.yml   playbooks/common.yml
#ansible-playbook -i inventory/test/hosts.yml -m command -a "whoami" --become
ansible-playbook -i inventory/test/hosts.yml playbooks/tests/test-become.yml

#Upgrade_python
ansible-playbook -i inventory/test/hosts.yml playbooks/python.yml

# Chrony Contigure
2. ansible-playbook   -i inventory/bldr-dev/hosts.yml   playbooks/07-chrony-config.yml
ansible-playbook   -i inventory/test/hosts.yml   playbooks/07-chrony-config.yml

#Preparation
3. ansible-playbook   -i inventory/bldr-dev/hosts.yml   playbooks/01-preparation.yml
ansible-playbook   -i inventory/test/hosts.yml   playbooks/01-preparation.yml
#Containerd Install
ansible-playbook   -i inventory/bldr-test/hosts.yml   playbooks/install-containerd.yml
ansible-playbook   -i inventory/test/hosts.yml   playbooks/install-containerd.yml

#Chrony COnfigure
ansible-playbook   -i inventory/bldr-test/hosts.yml   playbooks/07-chrony-config.yml --check



#Debug Ansible
ANSIBLE_DEBUG=true ansible-playbook -i inventory/test/hosts.yml playbooks/common.yml --ask-become-pass -vvv






# All control planes + workers
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/40-kubeadm.yml -e @vars/bldr-prod.yml --tags kubeadm

# Only control planes (init + join)
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/40-kubeadm.yml -e @vars/bldr-prod.yml --tags kube-master

# Only workers
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/40-kubeadm.yml -e @vars/bldr-prod.yml --tags kube-worker



ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/40-kubeadm-setup.yml
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/40-kubeadm-setup.yml --tags "kube-proxy,cilium"
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/40-kubeadm-setup.yml --tags vip-check
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/40-kubeadm-setup.yml --tags "vip-check,cp-health,kube-proxy,cilium"

ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/40-kubeadm-setup.yml --tags cluster-reset


#Tested Playbook
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/ssh-setup.yml --ask-pass
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/check-connectivity.yml

# -------------------------------------Common PKG-----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/00-common-pkg.yml -t blk-cluster-setup
# ------------------------------------- Common Preparation--------------------------------------------------------------
ansible-playbook   -i inventory/bldr-dev/hosts.yml   playbooks/01-common-preparation.yml -t blk-cluster-setup

# ------------------------------------- Chrony (NTP) -------------------------------------------------------------------
ansible-playbook   -i inventory/bldr-dev/hosts.yml   playbooks/02-chrony-config.yml -t blk-cluster-setup

# -------------------------------------Containerd-----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/03-containerd.yml -t blk-cluster-setup
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/03-containerd.yml -t containerd-install-and-config
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/03-containerd.yml -t containerd-install
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/03-containerd.yml -t containerd-config
# -------------------------------------etcd-----------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/02-setup-etcd.yml -t etcd-install
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/02-setup-etcd.yml -t generate-etcd-ssl-certificate
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/02-setup-etcd.yml -t etcd-config
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/02-setup-etcd.yml -t etcd-install-and-config
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/02-setup-etcd.yml -t etcd-cluster-validate
# -------------------------------------kubernetes pkg-------------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/04-kubernetes-pkg.yml -t blk-cluster-setup
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/04-kubernetes-pkg.yml -t install-kubernetes-pkg
# -------------------------------------kubelet config-------------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/05-kubelet-config.yml -t blk-cluster-setup
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/05-kubelet-config.yml -t kubelet-config

# -------------------------------------Control Plane LB-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/06-control-plane-lb.yml -t blk-cluster-setup

# -------------------------------------Control Plane (kubeadm init)-----------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/07-control-plane-init.yml -t blk-cluster-setup

# -------------------------------------CNI ( cilium)-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/09-cni-configure.yml -t blk-cluster-setup
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/09-cni-configure.yml -t cni-cilium-deploy
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/09-cni-configure.yml -t cni-cilium-hosts-config
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/00-common-pkg.yml -t cni-cilium-packages

# -------------------------------------Control Plane Join ( )-----------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/control-plane-join.yml -t blk-cluster-setup

# -------------------------------------Worker Join ( )-----------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/08-kube-worker-join.yml -t blk-cluster-setup

# -------------------------------------RBAC ( )-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/10-rbac-configure.yml -t blk-cluster-setup

# -------------------------------------CLuster Setup ( )-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/cluster-build.yml -t blk-cluster-setup

# -------------------------------------RESET (kubeadm )-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/99-cleanup.yml




# -------------------------------------NODE Exporter ( )-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/00-node-exporter.yml

# -------------------------------------Ingress Controller ( )-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/00-ingress-controller.yml

# -------------------------------------ArgoCD ( )-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/00-argocd.yml

# -------------------------------------STATE METRICS ( )-----------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/00-kubernetes-state-metrics.yml

# -------------------------------------CIS Permission ( )--------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/cis_file_permissions.yml


# -------------------------------------Firewalld ( )--------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/00-firewall-configure.yml

