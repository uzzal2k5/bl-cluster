spec:
  containers:
  - command:
    - kube-apiserver
    - --oidc-issuer-url=http://172.19.1.148:8080/realms/blinfra
    - --oidc-client-id=kubernetes
    - --oidc-username-claim=blkadmin
    - --oidc-groups-claim=groups

