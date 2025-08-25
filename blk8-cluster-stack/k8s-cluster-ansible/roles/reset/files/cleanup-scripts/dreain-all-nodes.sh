# Drain workers (skip master for now)
kubectl drain <node> --ignore-daemonsets --delete-local-data

# Reset kubeadm
sudo kubeadm reset -f

# Remove kubeconfig and cluster directories
sudo rm -rf /etc/kubernetes/
sudo rm -rf $HOME/.kube

