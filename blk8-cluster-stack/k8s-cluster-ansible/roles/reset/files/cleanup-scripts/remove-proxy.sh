kubectl delete daemonset kube-proxy -n kube-system --ignore-not-found
sudo rm -f /etc/cni/net.d/10-kube-proxy.conf
