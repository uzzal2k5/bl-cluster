#Tested Playbook
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/ssh-setup.yml --ask-pass
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/check-connectivity.yml


#--------------_PREPARE UTILITY SERVER---------------
ansible-playbook -i inventory/utility/hosts.yml playbooks/check-connectivity.yml
ansible-playbook -i inventory/utility/hosts.yml playbooks/00-install-podman.yml
ansible-playbook -i inventory/utility/hosts.yml playbooks/00-install-node-exporter.yml

ansible-playbook -i inventory/utility/hosts.yml playbooks/00-create-external-network.yml

ansible-playbook -i inventory/utility/hosts.yml playbooks/00-deploy-keycloak.yml
ansible-playbook -i inventory/utility/hosts.yml playbooks/00-deploy-monitoring-stack.yml

# ansible-playbook -i inventory/utility/hosts.yml playbooks/00-deploy-elk-stack.yml

