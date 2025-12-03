RBAC Native Access 
---
- **k8s-native**
This role will use to provide direct access without any OIDC/SSO 
Before run the native  playbook, update username nad namespace name where you want to provide access 
  - 
        ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/rbac/k8s-native-rbac.yml 
---
RBAC Read Write Access Through Keycloak
---
- **keycloak-rbac**
  Create Namspace [Keycloak Group Based ] RBAC Roles and RoleBinding

    ansible-playbook -i inventory/cmdr-dev/hosts.yml playbooks/rbac/keycloak-rbac.yml -e "ns=apihub-microservices"


Run everything RBAC
---
    ansible-playbook rbac-playbook.yml --tags rbac

Run only namespace creation
---
    ansible-playbook rbac-playbook.yml --tags namespace

Skip cluster-admin
---
    ansible-playbook rbac-playbook.yml --tags rbac --skip-tags cluster-admin


    ansible-playbook rbac-playbook.yml --tags "rbac" --skip-tags "namespace"
    ansible-playbook rbac-playbook.yml --tags "rbac" --skip-tags "cluster-admin"
    
    
    ansible-playbook rbac-playbook.yml --tags "read-only"
    ansible-playbook rbac-playbook.yml --tags "read-write"
    
    ansible-playbook rbac-playbook.yml --tags "cluster-admin"



Run everything
---
    ansible-playbook rbac.yml --tags rbac

Skip kubeconfig generation
---
    ansible-playbook rbac.yml --skip-tags kubeconfig

Only run cluster-admin tasks
---
    ansible-playbook rbac.yml --tags cluster-admin



Run all RBAC tasks
---
    ansible-playbook rbac.yml --tags rbac


Only create roles and bindings, skip kubeconfig generation
---
    ansible-playbook rbac.yml --skip-tags kubeconfig,pki

Only create cluster-admin bindings
---
    ansible-playbook rbac.yml --tags cluster-admin

OIDC LOGIN
---
    kubectl oidc-login setup --oidc-issuer-url=https://cmk8skclock.banglalink.net:8443/realms/banglalink-k8s --oidc-client-id=k8s-dev-client