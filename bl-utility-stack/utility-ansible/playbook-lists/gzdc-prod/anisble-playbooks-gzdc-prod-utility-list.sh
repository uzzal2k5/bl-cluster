#Tested Playbook
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/ssh/ssh-setup.yml --ask-pass
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/ssh/check-connectivity.yml


#--------------_PREPARE UTILITY SERVER---------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/ssh/check-connectivity.yml
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/podman/00-install-podman.yml
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/monitoring/00-install-node-exporter.yml
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/secret-management/00-secrets-managements.yml

ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/podman-network/00-create-external-network.yml

ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/access-management/00-deploy-keycloak.yml
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/monitoring/00-deploy-monitoring-stack.yml

# ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/00-deploy-elk-stack.yml

ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/cicd/00-deploy-jenkins.yml

ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/git/00-deploy-gitea.yml

#--------------CERT EXPORTER---------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/monitoring/cert-exporter-podman.yml


#--------------SETUP UTILITY SERVER---------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/setup-utility-stack.yml

#PGSQL----------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/postgres-ha/00-pg-master.yml
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/postgres-ha/00-pg-replica.yml



# ELK STACK ----------------------------------
# ------------ELASTICSEARCH---------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/observability/elasticsearch.yml
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/observability/create_pipelines.yml
# ------------KIBANA---------------------------
ansible-playbook -i inventory/gzdc-prod/hosts.yml playbooks/observability/kibana.yml