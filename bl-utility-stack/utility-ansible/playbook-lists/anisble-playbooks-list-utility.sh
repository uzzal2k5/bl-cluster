#Tested Playbook
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/ssh-setup.yml --ask-pass
# ------------------------------------- SSH Setup ----------------------------------------------------------------------
ansible-playbook -i inventory/bldr-dev/hosts.yml playbooks/check-connectivity.yml


#--------------_PREPARE UTILITY SERVER---------------
ansible-playbook -i inventory/utility/hosts.yml playbooks/check-connectivity.yml
ansible-playbook -i inventory/utility/hosts.yml playbooks/00-install-podman.yml


ansible-playbook -i inventory/utility/hosts.yml playbooks/00-deploy-keyclock.yml
ansible-playbook -i inventory/utility/hosts.yml playbooks/00-deploy-prometheus.yml
ansible-playbook -i inventory/utility/hosts.yml playbooks/00-deploy-elk-stack.yml
