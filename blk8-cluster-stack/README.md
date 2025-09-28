Make Projects To Deploy Kubernetes Cluster
---
<hr>
Deploy Kubernetes using Make [ Example .. ]

    make deploy ENV=bldr-prod
    make etcd ENV=bldr-dev
    make master ENV=bldr-test



<hr>

Reset Kubernetes Cluster
---
<hr>


    kubeadm reset -f --config=/etc/kubernetes/kubeadm-config.yaml

Kubernetes CLuster Deploy without Kube-Proxy
---
<hr>

    kubeadm init --config=/etc/kubernetes/kubeadm-config.yaml --upload-certs \
                 --skip-phases=addon/kube-proxy \
                 --ignore-preflight-errors=all \
                 --v=5


Encrypt Vault Password
---
    ansible-vault encrypt_string 'mypassword' --name 'vault_harbor_password'
