ansible-playbook -i inventory/bldr/hosts.yaml playbooks/src/etcd-source.yml
ansible-playbook -i inventory/bldr/hosts.yaml playbooks/src/etcd-source.yml
ansible-playbook -i inventory/bldr/hosts.yaml playbooks/etcd.yml


ansible-playbook -i inventory/bldr/hosts.yaml playbooks/03-setup-masters.yaml
ansible-playbook playbooks/install-chrony.yml -i inventory/hosts.yaml
