kubectl create secret tls dashboard-tls \
  --namespace kubernetes-dashboard \
  --cert=tls.crt \
  --key=tls.key
