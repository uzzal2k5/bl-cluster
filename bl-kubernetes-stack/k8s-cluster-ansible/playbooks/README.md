🔹 How this works

Each playbook in k8s_playbooks now has a tags field.

You can run only a specific section using --tags when calling ansible-playbook.

    # Run only K8S core setup
    ansible-playbook cluster-setup.yml --tags k8s-core
    
    # Run only CI/CD
    ansible-playbook cluster-setup.yml --tags cicd
    
    # Run only Monitoring
    ansible-playbook cluster-setup.yml --tags monitoring
    
    # Run multiple sections
    ansible-playbook cluster-setup.yml --tags k8s-core,monitoring


Optional plays (like Kubernetes Dashboard) can be uncommented and tagged easily.

---

**🔹 Benefits**

- **Modular execution**: run only what you need.

- **DRY**: no repeated `import_playbook` statements.

- **Easy maintenance**: add/remove sections by editing the list.

- **Clear logs**: `loop_control.label` prints the descriptive playbook name.