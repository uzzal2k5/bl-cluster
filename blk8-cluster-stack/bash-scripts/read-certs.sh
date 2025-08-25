#!/bin/bash
set -euo pipefail

CERT_DIR="./certs"

if [ ! -d "$CERT_DIR" ]; then
    echo "❌ Directory $CERT_DIR not found!"
    exit 1
fi

echo "🔍 Reading all certificates in $CERT_DIR (*.crt)"
echo "--------------------------------------------------"

for cert in "$CERT_DIR"/*.crt; do
    [ -e "$cert" ] || { echo "No .crt files found in $CERT_DIR"; exit 0; }

    echo "📄 Certificate: $cert"
    echo "--------------------------------------------------"

    # Show basic info
    openssl x509 -in "$cert" -noout -subject -issuer -dates

    # Show SANs if available
    echo "Subject Alternative Names (SAN):"
    openssl x509 -in "$cert" -noout -text | grep -A1 "Subject Alternative Name" | sed 's/^/  /'

    echo "--------------------------------------------------"
    echo
done
