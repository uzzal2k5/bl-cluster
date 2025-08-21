#!/usr/bin/env bash
url -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo cp kubectl /usr/bin/
sudo chmod  +x /usr/bin/kubectl
sudo kubectl  get nodes -o wide
sudo kubectl -n kube-system get pods -l k8s-app=cilium
cilium status --wait