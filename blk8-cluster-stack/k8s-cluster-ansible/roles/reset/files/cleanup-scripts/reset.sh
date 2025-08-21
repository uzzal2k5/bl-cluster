#!/bin/bash
set -e
echo ">>> kubeadm reset"
kubeadm reset -f

echo ">>> Removing network interfaces"
ip link delete cni0 || true
ip link delete flannel.1 || true

echo ">>> Cleaning kube dirs"
rm -rf /etc/kubernetes /var/lib/etcd /var/lib/cni /var/lib/kubelet /var/run/kubernetes
