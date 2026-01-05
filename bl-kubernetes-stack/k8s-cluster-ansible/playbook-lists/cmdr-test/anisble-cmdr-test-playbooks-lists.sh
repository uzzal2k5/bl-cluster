#!/usr/bin/env bash
# Packages:
brew install hudochenkov/sshpass/sshpass

# Encrypt it with Vault:
ansible-vault encrypt group_vars/all/vault.yml
ansible-vault decrypt group_vars/all/vault.yml
ansible-playbook -i inventory/cmdr-test/hosts.yml playbooks/ansiuser/create-ansiuser.yml --ask-vault-pass
ansible all -i inventory/cmdr-test/hosts.yml -m ping --vault-password-file .vault_pass.txt


#---INITIAL-------------------------------------------------------------------------------------------------------------
ansible all -i inventory/cmdr-test/hosts.yml -m ping
ansible all -i inventory/cmdr-test/hosts.yml -m ping
ansible-playbook -i inventory/cmdr-test/hosts.yml -m command -a "whoami" --become
ansible-playbook -i inventory/cmdr-test/hosts.yml playbooks/check-connectivity.yml
ansible-playbook -i inventory/cmdr-test/hosts.yml   playbooks/ansible_user/create-cluster-user.yml


#--- Dry Run Playbook Example ------------------------------------------------------------------------------------------
ansible-playbook   -i inventory/< env_name >/hosts.yml   playbooks/[ playbook ].yml --check

#--- Debug Ansible -----------------------------------------------------------------------------------------------------
ANSIBLE_DEBUG=true ansible-playbook -i inventory/< env_name >/hosts.yml playbooks/[ playbook ].yml --ask-become-pass -vvv



# Tested Playbook
# --- SSH Setup --------------------------------------------------------------------------------------------------------
ansible-playbook -i inventory/cmdr-test/hosts.yml playbooks/ssh/ssh-setup.yml --ask-pass
# --- SSH Connectivity Check -------------------------------------------------------------------------------------------
ansible-playbook -i inventory/cmdr-test/hosts.yml playbooks/ssh/check-connectivity.yml

