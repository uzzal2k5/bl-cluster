
Provide Namespace Access to an Existing Dashboard
---
    target_dashboard_service_Account: "{{ target_dahboard_sa }}"
    target_dashboard_namespace: "{{ target_dagboard_ns }}"

Example: 

Exiting Dashboard `apihub-microservice-dashboard` hosted in `apihub-microservice` namespace using NodePort `31243`    

- target_dashboard_sa: `apihub-microservice-sa`
- target_dashboard_ns: `apihub-microservice`

Permission Granted for the resource of namespace e.g : `apoihub-controller`