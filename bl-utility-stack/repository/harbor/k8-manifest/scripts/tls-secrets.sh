kubectl create secret tls harbor-tls \
  --cert=tls.crt \
  --key=tls.key \
  -n harbor
