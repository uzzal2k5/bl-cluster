make deploy ENV=bldr-prod
make etcd ENV=bldr-dev
make master ENV=bldr-test




kubeadm reset -f --config=/etc/kubernetes/kubeadm-config.yaml
kubeadm init --config=/etc/kubernetes/kubeadm-config.yaml --upload-certs --skip-phases=addon/kube-proxy --ignore-preflight-errors=all --v=5