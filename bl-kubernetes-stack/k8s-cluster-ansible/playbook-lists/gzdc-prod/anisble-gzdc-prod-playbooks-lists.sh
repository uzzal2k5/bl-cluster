#!/usr/bin/env bash
# Packages:
brew install hudochenkov/sshpass/sshpass

# Encrypt it with Vault:
ansible-vault encrypt group_vars/all/vault.yml
ansible-vault decrypt group_vars/all/vault.yml
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/ansiuser/create-ansiuser.yml --ask-vault-pass
ansible all -i inventory/gzdc-prod/hosts.yml -m ping --vault-password-file .vault_pass.txt


#---INITIAL-------------------------------------------------------------------------------------------------------------
ansible all -i inventory/gzdc-prod/hosts.yml -m ping
ansible all -i inventory/gzdc-prod/hosts.yml -m ping
ansible-playbook -i inventory/gzdc-prod/hosts.yml -m command -a "whoami" --become
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/ssh/check-connectivity.yml
ansible-playbook -i inventory/gzdc-prod/hosts.yml   playbooks/ansible_user/create-cluster-user.yml


#--- Dry Run Playbook Example ------------------------------------------------------------------------------------------
ansible-playbook   -i inventory/< env_name >/hosts.yml   playbooks/[ playbook ].yml --check

#--- Debug Ansible -----------------------------------------------------------------------------------------------------
ANSIBLE_DEBUG=true ansible-playbook -i inventory/< env_name >/hosts.yml playbooks/[ playbook ].yml --ask-become-pass -vvv



# BUILD CLUSTER ********************************************************************************************************
# --- CLuster Setup ( )-------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/cluster-build.yml -t blk-cluster-setup


# ROLE BASIS PLAYBOOKS *************************************************************************************************
# --- SSH Connectivity Check -------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/reboot/reboot-server.yml


#============================================_SETUP============================================

# --- SSH Setup --------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/ssh/ssh-setup.yml --ask-pass
# --- SSH Connectivity Check -------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/ssh/check-connectivity.yml


# K8S CLUSTER PLAYBOOKS ************************************************************************************************
# --- Common PKG--------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/00-common-pkg.yml

# --- Common Preparation------------------------------------------------------------------------------------------------
ansible-playbook   -i inventory/gzdc-prod/hosts.yml   playbooks/k8s-cluster/01-common-preparation.yml

# --- Chrony (NTP) -----------------------------------------------------------------------------------------------------
ansible-playbook   -i inventory/gzdc-prod/hosts.yml   playbooks/k8s-cluster/02-chrony-config.yml


# --- Containerd--------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/04-containerd.yml

# --- kubernetes pkg----------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/07-kubernetes-pkg.yml

## --- etcd [EXTERNAL ETCD CLUSTER ]-------------------------------------------------------------------------------------
#ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/etcd-cluster.yml

# --- kubelet config----------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/05-kubelet-config.yml

# --- Control Plane LB--------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/06-control-plane-lb.yml


# --- Control Plane (kubeadm init)--------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/08-control-plane-init.yml

# --- Control Plane Join ( )--------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/09-control-plane-join.yml

# --- Worker Join ( )---------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/10-kube-worker-join.yml

# --- Worker Label  ( ROLE )---------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/worker-label.yml


# ---CNI ( cilium)------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/11-cni-configure.yml


# --- CIS Permission ( )------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/12-cis-file-permissions.yml

# --- Ingress Controller [ Nginx Ingress ] -----------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/13-ingress-controller.yml





# MONITORING ***********************************************************************************************************
# --- NODE Exporter ( Prometheus )--------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/monitoring/00-node-exporter.yml

# --- STATE METRICS ( KSM)----------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/monitoring/01-kubernetes-state-metrics.yml


# --- Promtail [ Promtail ]---------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/monitoring/03-promtail.yml

# --- cAdvisor [ cAdvisor ]---------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/monitoring/04-cadvisor.yml

# --- cert exporter [ cert-exporter ]---------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/monitoring/05-cert-exporter.yml

# --- prometheus external [ prometheus-external ]---------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/monitoring/prometheus-external.yml

# CICD *****************************************************************************************************************
# --- ArgoCD ( )--------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/argocd/00-argocd.yml



# --- cAdvisor [ cAdvisor ]---------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/monitoring/05-fluentd.yml -t fluentd-secret


# --- Firewall [ Firewalld ]--------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/15-firewall-configure.yml


# RBAC *****************************************************************************************************************


#k8s-native RBAC--------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/rbac/create-k8s-native-rbac-role.yml

# Keycloak RBAC--------

ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/rbac/keycloak-rbac-read-write.yml -e "ns=apihub-microservice"

# Keycloak NS RBAC--------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/rbac/keycloak-ns.yml
#===========================================END CLUSTER =======================================

## --- RBAC ( )----------------------------------------------------------------------------------------------------------
#ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/16-k8s-dashboard.yml

ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-dashboard/k8s-ns-dashboard.yml -t dashboard-role

ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/add-dashboard/add-dashboard.yml -e "ns=apihub-microservice" -t dashboard-role



# ArgoCD RBAC
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/rbac/argocd-rbac.yml -e "ns=apihub-microservice"

# CLEANUP *******************RESET*******************************************************************************************
# --- RESET (kubeadm )--------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/cleanup/99-cleanup.yml


## --- Worker DRAIN  ( DELETE WORKER )---------------------------------------------------------------------------------------------------
#ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/k8s-cluster/worker-drain.yml



# Policy Audit--------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/policy-audit/policy-audit.yml -e "ns=apihub-microservice"


#Storage Class
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/storage-class/storage-class.yml


# Telnet
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/telnet/telnet.yml



# OPA--------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/opa/opa-policy.yml