# Grafana Admin Password [ansible vault should use]
echo -n "u88NlPByEWHO" | podman secret create gf_admin_password -

# Create secrets
podman secret create blk-ca ssl-certs/ca.crt
podman secret create blk-cert ssl-certs/blcert.crt
podman secret create blk-key ssl-certs/blcert.key
