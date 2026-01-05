#Tested Playbook
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/ssh-setup.yml --ask-pass
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/check-connectivity.yml


#--------------_PREPARE UTILITY SERVER---------------
ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/ssh/check-connectivity.yml
ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/podman/00-install-podman.yml
ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/monitoring/00-install-node-exporter.yml
ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/secret-management/00-secrets-managements.yml

ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/podman-network/00-create-external-network.yml

ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/access-management/00-deploy-keycloak.yml
ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/monitoring/00-deploy-monitoring-stack.yml -t deploy-grafana
ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/monitoring/00-deploy-monitoring-stack.yml -t  deploy-prometheus
# ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/elk/00-deploy-elk-stack.yml
# ELK STACK ----------------------------------
# ------------ELASTICSEARCH---------------------------
ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/observability/elasticsearch.yml

# ------------KIBANA---------------------------
ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/observability/kibana.yml


ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/cicd/00-deploy-jenkins.yml

#--------------SETUP UTILITY SERVER---------------
ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/setup-utility-stack.yml

