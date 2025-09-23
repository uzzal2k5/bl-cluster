#!/usr/bin/env bash
# Packages:
brew install hudochenkov/sshpass/sshpass

# Encrypt it with Vault:
ansible-vault encrypt group_vars/all/vault.yml
ansible-vault decrypt group_vars/all/vault.yml
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/ansiuser/create-ansiuser.yml --ask-vault-pass
ansible all -i inventory/bldr-prod/hosts.yml -m ping --vault-password-file .vault_pass.txt


#---INITIAL-------------------------------------------------------------------------------------------------------------
ansible all -i inventory/bldr-prod/hosts.yml -m ping
ansible all -i inventory/bldr-prod/hosts.yml -m ping
ansible-playbook -i inventory/bldr-prod/hosts.yml -m command -a "whoami" --become
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/check-connectivity.yml
ansible-playbook -i inventory/bldr-prod/hosts.yml   playbooks/ansible_user/create-cluster-user.yml


#--- Dry Run Playbook Example ------------------------------------------------------------------------------------------
ansible-playbook   -i inventory/< env_name >/hosts.yml   playbooks/[ playbook ].yml --check

#--- Debug Ansible -----------------------------------------------------------------------------------------------------
ANSIBLE_DEBUG=true ansible-playbook -i inventory/< env_name >/hosts.yml playbooks/[ playbook ].yml --ask-become-pass -vvv



# BUILD CLUSTER ********************************************************************************************************
# --- CLuster Setup ( )-------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/cluster-build.yml -t blk-cluster-setup


# ROLE BASIS PLAYBOOKS *************************************************************************************************
# --- SSH Setup --------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/ssh/ssh-setup.yml --ask-pass
# --- SSH Connectivity Check -------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/ssh/check-connectivity.yml


# K8S CLUSTER PLAYBOOKS ************************************************************************************************
# --- Common PKG--------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/00-common-pkg.yml

# --- Common Preparation------------------------------------------------------------------------------------------------
ansible-playbook   -i inventory/bldr-prod/hosts.yml   playbooks/k8s-cluster/01-common-preparation.yml

# --- Chrony (NTP) -----------------------------------------------------------------------------------------------------
ansible-playbook   -i inventory/bldr-prod/hosts.yml   playbooks/k8s-cluster/02-chrony-config.yml

# --- Private Registry--------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/03-private-registry.yml

# --- Containerd--------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/04-containerd.yml

# --- etcd [EXTERNAL ETCD CLUSTER ]-------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/etcd-cluster.yml

# --- kubelet config----------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/05-kubelet-config.yml

# --- Control Plane LB--------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/06-control-plane-lb.yml

# --- kubernetes pkg----------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/07-kubernetes-pkg.yml

# --- Control Plane (kubeadm init)--------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/08-control-plane-init.yml

# --- Control Plane Join ( )--------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/09-control-plane-join.yml

# --- Worker Join ( )---------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/10-kube-worker-join.yml

# --- Worker Label  ( ROLE )---------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/worker-label.yml

# --- Worker DRAIN  ( DELETE WORKER )---------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/worker-drain.yml

# ---CNI ( cilium)------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/11-cni-configure.yml

# --- CIS Permission ( )------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/12-cis-file-permissions.yml

# --- Ingress Controller [ Nginx Ingress ] -----------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/13-ingress-controller.yml

# --- RBAC ( )----------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/k8s-cluster/14-rbac-configure.yml

# --- Firewall [ Firewalld ]--------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/15-firewall-configure.yml


# --- RBAC ( )----------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/k8s-cluster/16-k8s-dashboard.yml



# MONITORING ***********************************************************************************************************
# --- NODE Exporter ( Prometheus )--------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/monitoring/00-node-exporter.yml

# --- STATE METRICS ( KSM)----------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/monitoring/01-kubernetes-state-metrics.yml

# --- Loki [ Grafana Loki ]---------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/monitoring/02-loki.yml

# --- Promtail [ Promtail ]---------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/monitoring/03-promtail.yml

# --- cAdvisor [ cAdvisor ]---------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/monitoring/04-cadvisor.yml

# CICD *****************************************************************************************************************
# --- ArgoCD ( )--------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/cicd/00-argocd.yml



# CLEANUP **************************************************************************************************************
# --- RESET (kubeadm )--------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/cleanup/99-cleanup.yml


#RBAC--------
ansible-playbook -i inventory/bldr-prod/hosts.yml playbooks/rbac/create-roles.yml