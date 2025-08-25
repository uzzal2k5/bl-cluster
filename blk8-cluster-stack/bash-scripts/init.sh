sudo kubeadm init \
  --apiserver-advertise-address=172.19.12.52 \
  --apiserver-bind-port=6443 \
  --control-plane-endpoint="cmvolk8devmaster02.banglalink.net:6443" \
  --pod-network-cidr=10.244.0.0/16 \
  --service-cidr=10.96.0.0/12 \
  --kubernetes-version=v1.30.4 \
  --upload-certs


        kubeadm
      - reset
      - --force
      - "--cri-socket={{ cri_socket }}"

kubeadm reset --force --cri_socket=


ls -l /etc/kubernetes/pki/
openssl x509 -in /etc/kubernetes/pki/apiserver.crt -text -noout


kubeadm init --config=/etc/kubernetes/kubeadm-config.yaml --upload-certs --ignore-preflight-errors=all --v=5

------------------------------------------------------------------------------------------------------------------------
[addons] Applied essential addon: kube-proxy

Your Kubernetes control-plane has initialized successfully!

To start using your cluster, you need to run the following as a regular user:

  mkdir -p $HOME/.kube
  sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
  sudo chown $(id -u):$(id -g) $HOME/.kube/config

Alternatively, if you are the root user, you can run:

  export KUBECONFIG=/etc/kubernetes/admin.conf

You should now deploy a pod network to the cluster.
Run "kubectl apply -f [podnetwork].yaml" with one of the options listed at:
  https://kubernetes.io/docs/concepts/cluster-administration/addons/

You can now join any number of control-plane nodes running the following command on each as root:

  kubeadm join 172.19.1.141:6443 --token q0y0mx.jslfdotze0i9sojh \
	--discovery-token-ca-cert-hash sha256:57dd52f8a081b981ea5e4068e5a3c180aab421f3f861f664f17f7c4b2fcbf352 \
	--control-plane --certificate-key 6974271d471ad83ec586a3487cf8877ba57356a4967e60c52ecf7385b210102c

Please note that the certificate-key gives access to cluster sensitive data, keep it secret!
As a safeguard, uploaded-certs will be deleted in two hours; If necessary, you can use
"kubeadm init phase upload-certs --upload-certs" to reload certs afterward.

Then you can join any number of worker nodes by running the following on each as root:

kubeadm join 172.19.1.141:6443 --token q0y0mx.jslfdotze0i9sojh \
	--discovery-token-ca-cert-hash sha256:57dd52f8a081b981ea5e4068e5a3c180aab421f3f861f664f17f7c4b2fcbf352
[blkadmin@cmvolk8devmaster01 ~]$



kubectl taint nodes cmvolk8devmaster01.banglalink.net node-role.kubernetes.io/control-plane:NoSchedule-
kubectl taint nodes cmvolk8devmaster01.banglalink.net node-role.kubernetes.io/control-plane:NoSchedule
