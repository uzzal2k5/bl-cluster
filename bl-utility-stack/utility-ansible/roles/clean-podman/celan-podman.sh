umount -l cmvolutility01.banglalink.net/lib/containers/overlay-containers/c7487a426329c289d0f8759c22570dd6d8f62791bba25437103aa78ae9f25445/userdata/shm
rm -rf /app/cmvolutility01.banglalink.net
rm -rf  /run/containers
/etc/containers



#------------
dnf autoremove podman

for mnt in $(mount | grep cmvolutility04.banglalink.net/lib/containers | awk '{print $3}'); do
    echo "Unmounting $mnt"
    umount -l "$mnt"
done
rm -rf cmvolutility03.banglalink.net

find  / -name containers
sudo find / -type d -name "containers" 2>/dev/null
sudo find / -type d -name "containers" -exec rm -rf {} +
/var/lib/cni

sudo find / -type d -name "cni" 2>/dev/null
sudo find / -type d -name "cni" -exec rm -rf {} +


sudo find / -type d -name "portainer" 2>/dev/null
sudo find / -type d -name "portainer" -exec rm -rf {} +





rm -rf cmvolutility03.banglalink.net/lib/containers
