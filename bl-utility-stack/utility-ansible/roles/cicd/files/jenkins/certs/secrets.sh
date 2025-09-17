
# Jenkins Admin Password
echo -n "uJ88NlPByEKiHOs" | podman secret create jenkins_admin_password -

# Jenkins Keystore
podman secret create jenkins-keystore keystore/jenkins.jks

# Keystore  [ jks ] Certificate Store Password
echo -n 'changeit' | podman secret create jks_store_password -


