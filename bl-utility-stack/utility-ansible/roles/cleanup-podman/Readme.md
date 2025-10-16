
Remove Podman
---
    dnf autoremove podman -y
    host_name=cmvolutility04.banglalink.net
    for mnt in $(mount | grep $host_name/lib/containers | awk '{print $3}'); do
        echo "Unmounting $mnt"
        umount -l "$mnt"
    done
    rm -rf $host_name

# Remove containder
    sudo find / -type d -name "containers" 2>/dev/null
    sudo find / -type d -name "containers" -exec rm -rf {} +

# Remove CNI
    sudo find / -type d -name "cni" 2>/dev/null
    sudo find / -type d -name "cni" -exec rm -rf {} +

# Remove Portainer if exist
    sudo find / -type d -name "portainer" 2>/dev/null
    sudo find / -type d -name "portainer" -exec rm -rf {} +


