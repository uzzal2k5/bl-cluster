- Pod Security Admission (PSA)
- Pod Security Standards (PSS)
- Open Policy Agent (OPA)

1️⃣ What is OPA?

Open Policy Agent (OPA) is a policy-as-code engine that allows you to enforce rules on your systems declaratively.

- You write policies in a language called Rego.

- OPA evaluates JSON/YAML objects against these policies.

- Returns allow/deny decisions (or other structured outputs).

In Kubernetes, OPA is commonly used to control what resources can be created or modified, acting as a custom admission controller.

2️⃣ How OPA works in Kubernetes

1. Developer tries to deploy a pod or resource: kubectl apply -f pod.yaml

2. OPA (with Gatekeeper) intercepts the request as an admission webhook.

3. OPA evaluates the request against your Rego policies.

4. OPA returns allow or deny:

   - If deny, Kubernetes rejects the deployment with a message.

   - If allow, the resource is created.

3️⃣ Example Use Cases

- Force all pods to run as non-root.

- Restrict container images to approved registries.

- Enforce labels or annotations on all resources.

- Deny hostPath volumes or privileged containers.

- Enforce resource limits or custom configurations.

4️⃣ Components

|     Component      | Purpose                                                     |
|:------------------:|:------------------------------------------------------------|
|   OPA              | Policy engine that evaluates requests using Rego            |
|     Gatekeeper     | Kubernetes integration; runs OPA as an admission controller |
| ConstraintTemplate | Defines a reusable policy (like "non-root containers")      |
|     Constraint     | Applies the template to specific namespaces or clusters     |

5️⃣ Advantages of OPA

- Centralized policy management for multiple clusters.

- Declarative, code-based rules (Rego is flexible).

- Audit and reporting — can run policies in “dry-run” mode.

- Works for anything JSON/YAML, not just Kubernetes.

6️⃣ Why OPA is useful

- Centralized control: One place to enforce cluster-wide or namespace-specific policies.

- Customizable: Policies can be as simple or complex as needed.

- Auditable: Can run in dry-run mode to report violations without blocking deployments.



✅ Text-based visual diagram showing how OPA/Gatekeeper intercepts pod creation in Kubernetes and enforces policies:

        +---------------------+
        | Developer           |
        | (kubectl apply pod) |
        +---------------------+
        |
        v
        +---------------------+
        | Kubernetes API      |
        | Server              |
        +---------------------+
        |
        v
        +---------------------+
        | Admission Controllers|
        |  (Mutating / Validating) |
        +---------------------+
        |
        v
        +---------------------+
        | Gatekeeper / OPA    |
        | - Receives the Pod  |
        |   creation request  |
        | - Evaluates Rego    |
        |   policies          |
        +---------------------+
        |
        v
        +-------------------------+
        | Decision:               |
        |                         |
        | [ALLOW]   ---> Pod is created in the cluster
        | [DENY]    ---> Pod is rejected, error message returned
        +-------------------------+
        |
        v
        +---------------------+
        | Kubernetes Cluster  |
        | - If allowed, pod   |
        |   is scheduled on   |
        |   nodes             |
        +---------------------+


✅ Key Points:

1. Gatekeeper runs as an admission webhook in the cluster.

2. Every Pod creation request passes through Gatekeeper before being persisted.

3. Rego policies are evaluated for containers and initContainers.

4. If any rule is violated (e.g., runAsNonRoot: true missing), the request is rejected.

5. Works alongside Pod Security Admission (PSA) for layered enforcement.



✅ combined text-based diagram showing how Pod Security Admission (PSA) and OPA/Gatekeeper work together to enforce security in a Kubernetes namespace:
        
        +---------------------+
        | Developer           |
        | (kubectl apply pod) |
        +---------------------+
        |
        v
        +---------------------+
        | Kubernetes API      |
        | Server              |
        +---------------------+
        |
        v
        +------------------------------+
        | Pod Security Admission (PSA) |
        | - Checks namespace labels:   |
        |   pod-security.kubernetes.io/enforce=restricted |
        | - Enforces baseline security |
        |   best practices:            |
        |     * Non-root containers    |
        |     * No privilege escalation|
        |     * No hostPath volumes    |
        +------------------------------+
        |
        v
        [PSA Decision]
           ----------------
        | ALLOW -> forward to OPA/Gatekeeper
        | DENY  -> request rejected with PSA error
        |
        v
        +---------------------+
        | Gatekeeper / OPA    |
        | - Receives pod      |
        |   creation request  |
        | - Evaluates Rego    |
        |   policies:         |
        |     * Non-root containers check (optional extra) |
        |     * Allowed images only                       |
        |     * Required labels / annotations            |
        +---------------------+
        |
        v
        [OPA Decision]
           ----------------
        | ALLOW -> Pod is created in cluster
        | DENY  -> Request rejected with policy violation message
        |
        v
        +---------------------+
        | Kubernetes Cluster  |
        | - Pod scheduled on  |
        |   nodes if allowed  |
        +---------------------+


✅ Key Points:

1. PSA is the first layer: enforces standard security practices automatically.

2. OPA/Gatekeeper is the second layer: enforces custom policies specific to your organization.

3. Requests must pass both layers to be deployed.

4. Developers attempting to deploy root containers or disallowed resources will be rejected.