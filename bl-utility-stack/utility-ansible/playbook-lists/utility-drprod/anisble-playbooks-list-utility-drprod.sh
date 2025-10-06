#Tested Playbook
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/ssh-setup.yml --ask-pass
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/check-connectivity.yml


#--------------_PREPARE UTILITY SERVER---------------
ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/check-connectivity.yml
ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/00-install-podman.yml
ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/00-install-node-exporter.yml
ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/00-secrets-managements.yml

ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/00-create-external-network.yml

ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/00-deploy-keycloak.yml
ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/00-deploy-monitoring-stack.yml

# ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/00-deploy-elk-stack.yml

ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/00-deploy-jenkins.yml

ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/00-deploy-gitea.yml
#--------------SETUP UTILITY SERVER---------------
ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/setup-utility-stack.yml



#PGSQL----------
ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/postgres-ha/00-pg-master.yml
ansible-playbook -i inventory/utility-drprod/hosts.yml playbooks/postgres-ha/00-pg-replica.yml