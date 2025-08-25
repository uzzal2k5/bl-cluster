 Uninstall via cilium CLI
sudo cilium uninstall --kubeconfig /etc/kubernetes/admin.conf || true

# Remove leftover Cilium files
sudo rm -rf /var/lib/cilium
sudo rm -rf /var/run/cilium
sudo rm -rf /var/run/cilium/cilium.sock

# Restart kubelet
sudo systemctl restart kubelet