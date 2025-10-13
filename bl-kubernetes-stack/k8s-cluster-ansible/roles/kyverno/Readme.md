
Add a Kyverno policy to block modification or deletion

Install Kyverno if you haven’t already:

    kubectl create -f https://github.com/kyverno/kyverno/releases/download/v1.11.2/install.yaml

Then apply this ClusterPolicy:

    apiVersion: kyverno.io/v1
    kind: ClusterPolicy
    metadata:
    name: protect-protected-rbac
    spec:
    validationFailureAction: enforce
    background: true
    rules:
    - name: deny-modify-protected-rbac
    match:
    resources:
    kinds:
      - Role
      - RoleBinding
      - ServiceAccount
      namespaces:
      - apihub-microservices
      preconditions:
      all:
      - key: "{{ request.operation }}"
      operator: In
      value:
      - UPDATE
      - DELETE
      validate:
      message: "Modification or deletion of protected RBAC resources is not allowed."
      deny:
      conditions:
      any:
      - key: "{{ request.object.metadata.labels.protected }}"
      operator: Equals
      value: "true"


✅ Behavior after applying

| Action                         | Protected SA/Role/Binding | Other Objects |
| :----------------------------- | :------------------------ | :------------ |
| `kubectl get`                  | ✅ Allowed                 | ✅ Allowed     |
| `kubectl edit`                 | 🚫 Denied                 | ✅ Allowed     |
| `kubectl delete`               | 🚫 Denied                 | ✅ Allowed     |
| `kubectl apply` (for new Role) | ✅ Allowed                 | ✅ Allowed     |




⚙️ Optional — Expand protection

If you also want to protect ConfigMaps or Secrets (for example Dashboard’s kubernetes-dashboard-csrf), just add to kinds::

    kinds:
      - Role
      - RoleBinding
      - ServiceAccount
      - Secret
      - ConfigMap