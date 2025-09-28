 Inventory list based on environment name. Such as dev, test, prod

         inventory
            - bldr-dev  -> Dev environments
            - bldr-test -> Test Environments
            - bldr-prod -> Prod Environments




**🔹 What is `group_vars`?**

`group_vars` is a special directory in Ansible where you define variables that automatically apply to all hosts in a specific inventory group.  
This helps you organize variables per group of hosts instead of repeating them in playbooks or host files.

---

**🔹 Where can `group_vars` be placed?**

You can define `group_vars` in two main locations:

**1. At the playbook (project) root** → `group_vars/` sits alongside your main playbook.

**2. Inside the inventory directory** → useful if you want group variables tied to a specific inventory (e.g., dev, staging, prod).

---

**🔹 Why use `group_vars` at the root?**

- Keeps **common, environment-agnostic variables** at the project level.

- Makes playbooks more **portable**: you can switch inventories (dev, staging, prod) while reusing the same `group_vars` structure.

- Provides **clean separation** from `roles/`, where variables are role-specific.

---

**🔹 Special groups**

- `group_vars/all.yml` → applies to all hosts in your inventory.

- You can also create subdirectories for structure, e.g. `group_vars/prod/webservers.yml`.
---

**🔹 Variable precedence**

Ansible follows a strict precedence order. Simplified:

    Playbook vars > Role defaults > group_vars/host_vars > Inventory vars


`group_vars` is not the highest in priority, but it’s one of the most common places to define shared configuration.

**✅ In summary**

- `group_vars` lets you assign variables to groups of hosts **automatically.**

- Ansible loads these files behind the scenes whenever you run against those groups.

- When placed at the **root of your project**, `group_vars` becomes a central location for defining group-wide or global (`all.yml`) variables.



✅ Notes

- This config applies **to all hosts** when placed in `group_vars/all.yml`.

- You can override per host or per group if needed in `host_vars` or `group_vars/<group>.yml`.

- Multiplexing + keepalive improves performance for large inventories.