    # 1) list argocd secrets (so you can see common secret names)
    kubectl -n argocd get secrets
    
    # 2) Try the most common secret used for initial password
    kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 --decode ; echo
