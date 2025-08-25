kubectl -n kube-system patch deployment coredns \
  --patch 'spec:
    template:
      spec:
        tolerations:
        - key: "node-role.kubernetes.io/master"
          operator: "Exists"
          effect: "NoSchedule"
        - key: "CriticalAddonsOnly"
          operator: "Exists"'