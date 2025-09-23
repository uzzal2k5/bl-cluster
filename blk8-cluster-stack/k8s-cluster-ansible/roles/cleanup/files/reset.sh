#!/bin/bash
#========================================================
# Kubernetes Full Cluster Cleanup Script
# - Uninstall Cilium
# - Remove kube-proxy
# - Reset kubeadm
# - Clean CNI and kubelet state
#========================================================

set -euo pipefail
IFS=$'\n\t'

echo "⚠️  WARNING: This will reset the Kubernetes cluster on this node!"
read -p "Continue? [y/N]: " confirm
if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    echo "Aborted."
    exit 0
fi

#-------------------------
# Uninstall Cilium
#-------------------------
echo "🧹 Uninstalling Cilium..."
if command -v cilium &>/dev/null; then
    sudo cilium uninstall --kubeconfig /etc/kubernetes/admin.conf || true
fi
sudo rm -rf /var/run/cilium 2>/dev/null || true

#sudo umount -l /var/run/cilium/cgroupv2 || true
sudo rm -rf /var/run/cilium

sudo rm -rf /var/lib/cilium /var/run/cilium /var/run/cilium/cilium.sock || true
#cilium cleanup --force
# Restart kubelet to clean state
sudo systemctl restart kubelet

#-------------------------
# Remove kube-proxy
#-------------------------
echo "🧹 Removing kube-proxy..."
kubectl delete daemonset kube-proxy -n kube-system --ignore-not-found || true
sudo rm -f /etc/cni/net.d/10-kube-proxy.conf || true

#-------------------------
# Drain node (skip master confirmation)
#-------------------------
read -p "Drain this node? [y/N]: " drain
if [[ "$drain" == "y" || "$drain" == "Y" ]]; then
    NODE_NAME=$(kubectl get nodes -o jsonpath='{.items[0].metadata.name}')
    kubectl drain "$NODE_NAME" --ignore-daemonsets --delete-local-data || true
fi

#-------------------------
# Reset kubeadm
#-------------------------
echo "🧹 Resetting kubeadm..."
sudo kubeadm reset -f
sudo crictl images -q | sudo xargs -r -n1 crictl rmi

# Remove kubeconfig and cluster directories
sudo rm -rf /etc/kubernetes/ $HOME/.kube || true

#-------------------------
# Stop container runtime
#-------------------------
echo "🛑 Stopping kubelet and containerd..."
sudo systemctl stop kubelet || true
sudo systemctl stop containerd || true

#-------------------------
# Clean CNI and kubelet state
#-------------------------
echo "🧹 Cleaning CNI and kubelet state..."
sudo rm -rf /var/lib/cni/ /var/lib/kubelet/* /etc/cni/net.d/ /var/run/kubernetes/ /var/run/kubelet/ || true

echo "✅ Cleanup completed. Node is ready for fresh kubeadm init."
