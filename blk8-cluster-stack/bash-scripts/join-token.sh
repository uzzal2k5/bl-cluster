#Step 1: cmvolk8devmaster01
sudo mkdir -p /root/k8s-backup
sudo cp -a /etc/kubernetes /root/k8s-backup/etc-kubernetes-$(date +%Y%m%d%H%M)
sudo cp -a /etc/kubernetes/admin.conf /root/k8s-backup/


# run on master01:
sudo kubeadm init phase upload-certs --upload-certs --kubeconfig /etc/kubernetes/admin.conf

[root@cmvolk8devmaster01 k8s-backup]# kubeadm init phase upload-certs --upload-certs --kubeconfig /etc/kubernetes/admin.conf
[upload-certs] Storing the certificates in Secret "kubeadm-certs" in the "kube-system" Namespace
[upload-certs] Using certificate key:
41ce9a256ddaee2e0aa8d01b83e5d4b456e5e8217773193651a16cac98042cd7
[root@cmvolk8devmaster01 k8s-backup]#

# using the certificate-key you got from previous step:
sudo kubeadm token create --print-join-command --certificate-key b5b02263555853a12eff718f635612b9ae280f64abc2bfc07b7789d2634a6f9e


kubeadm join 172.19.12.51:6443 \
  --token r4gfx0.zs6foa0rzj0pr9mr \
  --discovery-token-ca-cert-hash sha256:58667aab8b85650a3ab0084b162b7ba039dfa61f9151edd1a8c02b247f4cc9c0 \
  --control-plane --certificate-key 41ce9a256ddaee2e0aa8d01b83e5d4b456e5e8217773193651a16cac98042cd7