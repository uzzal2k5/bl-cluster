#!/bin/bash
#========================================================
# Kubernetes Cluster Cleanup Script
# - Remove kube-proxy
# - Reset kubeadm
# - Clean CNI and kubelet state
#========================================================

set -euo pipefail
IFS=$'\n\t'

KUBECTL="/usr/local/bin/kubectl"

echo "⚠️  WARNING: This will reset the Kubernetes cluster on this node!"
read -p "Continue? [y/N]: " confirm
if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    echo "Aborted."
    exit 0
fi

#-------------------------
# Remove kube-proxy
#-------------------------
echo "🧹 Removing kube-proxy..."
$KUBECTL delete daemonset kube-proxy -n kube-system --ignore-not-found || true
sudo rm -f /etc/cni/net.d/10-kube-proxy.conf || true

#-------------------------
# Drain node (optional)
#-------------------------
read -p "Drain this node? [y/N]: " drain
if [[ "$drain" == "y" || "$drain" == "Y" ]]; then
    NODE_NAME=$($KUBECTL get nodes -o jsonpath='{.items[0].metadata.name}')
    $KUBECTL drain "$NODE_NAME" --ignore-daemonsets --delete-local-data || true
fi

#-------------------------
# Reset kubeadm
#-------------------------
echo "🧹 Resetting kubeadm..."
sudo kubeadm reset -f

# Remove container runtime images
if command -v crictl &>/dev/null; then
    sudo crictl images -q | sudo xargs -r -n1 crictl rmi
fi

# Remove kubeconfig and cluster directories
sudo rm -rf /etc/kubernetes/ $HOME/.kube || true

#-------------------------
# Stop kubelet and container runtime
#-------------------------
echo "🛑 Stopping kubelet and containerd..."
sudo systemctl stop kubelet || true
sudo systemctl stop containerd || true

#-------------------------
# Clean CNI and kubelet state
#-------------------------
echo "🧹 Cleaning CNI and kubelet state..."
sudo rm -rf /var/lib/kubelet/*  /var/run/kubernetes/ /var/run/kubelet/ || true

echo "✅ Cleanup completed. Node is ready for fresh kubeadm init."
