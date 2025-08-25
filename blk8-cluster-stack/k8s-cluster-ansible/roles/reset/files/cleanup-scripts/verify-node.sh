sudo crictl ps -a
sudo crictl rm $(sudo crictl ps -a -q) || true

kubectl get nodes
kubectl get pods -A
