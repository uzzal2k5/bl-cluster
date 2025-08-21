#!/bin/bash
# generate-jenkins-cert.sh
# Script to generate Jenkins HTTPS JKS keystore for jenkins.shafiq.local

set -e

CERTS_DIR="certs"
KEYSTORE_FILE="$CERTS_DIR/jenkins.jks"
STOREPASS="changeit"
KEYPASS="changeit"
ALIAS="jenkins"
VALIDITY_DAYS=365
DNAME="CN=jenkins.shafiq.local, OU=IT, O=Shafiq Corp, L=Dhaka, S=Dhaka, C=BD"

# Create directory if it doesn't exist
mkdir -p "$CERTS_DIR"

# Generate the Java Keystore
keytool -genkeypair \
  -alias "$ALIAS" \
  -keyalg RSA \
  -keysize 4096 \
  -validity "$VALIDITY_DAYS" \
  -keystore "$KEYSTORE_FILE" \
  -storepass "$STOREPASS" \
  -keypass "$KEYPASS" \
  -dname "$DNAME"

echo "✅ Jenkins keystore created at: $KEYSTORE_FILE"
echo "   Store password: $STOREPASS"
echo "   Key password:   $KEYPASS"
