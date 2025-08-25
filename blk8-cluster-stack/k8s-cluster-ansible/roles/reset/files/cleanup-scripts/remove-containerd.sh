# Stop kubelet & containerd
sudo systemctl stop kubelet
sudo systemctl stop containerd

# Remove CNI, Kubernetes network state
sudo rm -rf /var/lib/cni/
sudo rm -rf /var/lib/kubelet/*
sudo rm -rf /etc/cni/net.d/
sudo rm -rf /var/run/kubernetes/
sudo rm -rf /var/run/kubelet/
