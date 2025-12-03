Create Vault Encrypted Password
---
    ansible-vault encrypt_string 'MySecret123!' --name 'vault_harbor_password'


**🔹 Components**

1. `ansible-vault encrypt_string`

   - Tells Ansible you want to encrypt a single string rather than a file.

   - This is useful for embedding secrets directly in playbooks or vars files.  
   

2. `'mypassword'`

   - The plain text value you want to encrypt.

   - In real use, this could be a password, API key, or token.  
   

3. `--name 'vault_harbor_password'`

   - The **variable name** that will hold the encrypted value.

   - After encryption, you can reference it as `{{ vault_harbor_password }}` in your playbooks.

5. Password Decrypt Sample < dep.txt>

        ansible-vault decrypt inventory/cmdr-prod/group_vars/all/dep.txt --vault-password-file .vault_pass.txt