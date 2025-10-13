    # 1) list argocd secrets (so you can see common secret names)
    kubectl -n argocd get secrets
    
    # 2) Try the most common secret used for initial password
    kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 --decode ; echo

1. Edit ArgoCD Configmap [argocd-cm]
    
        kubectl -n argocd edit configmap argocd-cm
        ---
        data:
          url: https://172.19.1.79:31068
          dex.config: |
            connectors:
              - type: oidc
                id: keycloak
                name: Keycloak
                config:
                  issuer: https://cmk8skclock.banglalink.net:8443/realms/banglalink-k8s
                  clientID: argocd-client
                  clientSecret: roVDSy43Hu9IkbAgsGW03IYx78msGAzV
                  redirectURI: https://172.19.1.79:31068/api/dex/callback
                  insecureSkipVerify: true 


2. Edit ArgoCD RBAC Configmap [argocd-rbac-cm]
    
        kubectl -n argocd edit configmap argocd-rbac-cm
        ---
        apiVersion: v1
        kind: ConfigMap
        metadata:
          name: argocd-rbac-cm
          namespace: argocd
          labels:
            app.kubernetes.io/name: argocd-rbac-cm
            app.kubernetes.io/part-of: argocd
        data:
          policy.default: role:readonly
          policy.csv: |
            # --- Roles ---
            p, role:admin, applications, *, *, allow
            p, role:admin, clusters, *, *, allow
            p, role:admin, repositories, *, *, allow
            p, role:admin, projects, *, *, allow
            p, role:developer, applications, get, *, allow
            p, role:developer, applications, sync, *, allow
            p, role:developer, applications, update, *, allow
            p, role:developer, projects, get, *, allow
        
            # --- Group to role mapping ---
            g, argocd-admin, role:admin
            g, argocd-dev, role:developer
    
3. Rollout ArgoCD Server [argocd-server] 

  
    kubectl -n argocd rollout restart deployment argocd-server
    
    
    
    
4. Create ArgoCD [keycloak] Client

    
    Client ID : argocd-client
    Root URL: https://172.19.1.79:31068
    Valid redirect URIs:  https://172.19.1.79:31068/api/dex/callback
