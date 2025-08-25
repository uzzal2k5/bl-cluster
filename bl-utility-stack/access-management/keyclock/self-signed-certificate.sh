#!/bin/bash
set -e

CERT_DIR="certs"
DOMAIN="cmvolharbor01.banglalink.net"

mkdir -p "$CERT_DIR"

echo "Generating self-signed certificate for $DOMAIN..."

openssl req -x509 -nodes -newkey rsa:4096 \
  -keyout "$CERT_DIR/privkey.pem" \
  -out "$CERT_DIR/fullchain.pem" \
  -days 365 \
  -subj "/C=US/ST=State/L=City/O=Banglalink Org/OU=IT Department/CN=$DOMAIN"

echo "✅ Certificate and key generated:"
echo "   - $CERT_DIR/fullchain.pem"
echo "   - $CERT_DIR/privkey.pem"
