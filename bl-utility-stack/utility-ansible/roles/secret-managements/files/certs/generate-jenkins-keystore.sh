openssl pkcs12 -export \
  -in ssl-certs/blcert.crt \
  -inkey ssl-certs/blcert.key \
  -certfile ssl-certs/ca.crt \
  -name "blcert" \
  -out pks12/blcert.p12

# Generate jks for keycloak
keytool -importkeystore \
  -deststorepass changeit \
  -destkeypass changeit \
  -destkeystore keystore/jenkins.jks \
  -srckeystore pks12/blcert.p12 \
  -srcstoretype PKCS12 \
  -srcstorepass changeit \
  -alias blcert

# Generate jks for Jenkins
keytool -importkeystore \
  -deststorepass changeit \
  -destkeypass changeit \
  -destkeystore keystore/keycloak.jks \
  -srckeystore pks12/blcert.p12 \
  -srcstoretype PKCS12 \
  -srcstorepass changeit \
  -alias blcert
