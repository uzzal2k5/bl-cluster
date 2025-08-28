#!/bin/bash
# Script to set CIS worker file permissions

declare -A FILE_PERMISSIONS=(
    ["/etc/systemd/system/kubelet.service.d/10-kubeadm.conf"]="600"
    ["/var/lib/kubelet/config.yaml"]="600"
    ["/etc/kubernetes/kubelet.conf"]="600"
    ["/var/lib/kubelet/pki/kubelet-client-current.pem"]="644"
    ["/var/lib/kubelet/pki/kubelet-client-current.key"]="600"
)

for file in "${!FILE_PERMISSIONS[@]}"; do
    if [ -f "$file" ]; then
        chmod "${FILE_PERMISSIONS[$file]}" "$file"
        echo "Set ${FILE_PERMISSIONS[$file]} permissions for $file"
    else
        echo "File not found: $file"
    fi
done

echo "CIS worker file permissions updated successfully."
