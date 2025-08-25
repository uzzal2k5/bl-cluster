#!/usr/bin/env bash
url -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo cp kubectl /usr/bin/
sudo chmod  +x /usr/bin/kubectl
sudo kubectl  get nodes -o wide
sudo kubectl -n kube-system get pods -l k8s-app=cilium
cilium status --wait
#Verify Cilium
sudo kubectl get pods -n kube-system -l k8s-app=cilium -o wide

#Test DNS Resolution
sudo kubectl get pods -n kube-system -l k8s-app=kube-dns -o wide

sudo kubectl run -i --tty --rm debug --image=busybox --restart=Never -- nslookup kubernetes.default
