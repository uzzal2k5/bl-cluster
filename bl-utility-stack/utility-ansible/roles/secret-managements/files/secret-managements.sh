# Keycloak DB [ Postgresql ]credentials
echo -n "dqRn52qy1bXe" | podman secret create kc_db_password -

# Keycloak Admin Password
echo -n "QsFWRV025tjH" | podman secret create kc_admin_password -

# Grafana Admin Password
echo -n "u88NlPByEWHO" | podman secret create gf_admin_password -

# SSL P12 Certificate Store Password
echo -n "6CRql5Ig6Mtz" | podman secret create p12_store_password -

# Keystore  [ jks ] Certificate Store Password
echo -n "changeit" | podman secret create jks_store_password -

# Jenkins Admin Password
echo -n "uJ88NlPByEKiHOs" | podman secret create jenkins_admin_password -


# Create secrets
podman secret create blk-ca ./certs/ssl-certs/ca.crt
podman secret create blk-cert ./certs/ssl-certs/blcert.crt
podman secret create blk-key ./certs/ssl-certs/blcert.key
# Keystore
podman secret create keycloak-keystore ./certs/keystore/keycloak.jks
podman secret create jenkins-keystore ./certs/keystore/jenkins.jks