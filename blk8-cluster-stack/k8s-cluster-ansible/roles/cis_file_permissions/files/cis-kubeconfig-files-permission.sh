#!/bin/bash
# Script to set permissions for Kubernetes config files

CONFIG_FILES=(
    "/etc/kubernetes/admin.conf"
    "/etc/kubernetes/scheduler.conf"
    "/etc/kubernetes/controller-manager.conf"
    "/etc/kubernetes/kubelet.conf"
)

for file in "${CONFIG_FILES[@]}"; do
    if [ -f "$file" ]; then
        chmod 644 "$file"
        echo "Set 644 permissions for $file"
    else
        echo "File not found: $file"
    fi
done

echo "Permissions updated successfully."
