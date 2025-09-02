#!/bin/bash

# Script: generate-cert.sh
# Purpose: Generate a self-signed SSL certificate using OpenSSL

# Variables
CERT_DIR="certs"
KEY_FILE="$CERT_DIR/kc_privkey.pem"
CERT_FILE="$CERT_DIR/kc_fullchain.pem"
DAYS_VALID=365
CONFIG_FILE="$CERT_DIR/openssl.cnf"

# Check if OpenSSL is installed
if ! command -v openssl &> /dev/null
then
    echo "OpenSSL not found. Please install OpenSSL first."
    exit 1
fi

# Check if config file exists
if [ ! -f "$CONFIG_FILE" ]; then
    echo "OpenSSL config file ($CONFIG_FILE) not found!"
    exit 1
fi

# Generate self-signed certificate
echo "Generating self-signed certificate..."
openssl req -x509 -nodes -days $DAYS_VALID -newkey rsa:2048 \
    -keyout "$KEY_FILE" -out "$CERT_FILE" -config "$CONFIG_FILE"

if [ $? -eq 0 ]; then
    echo "Certificate generated successfully:"
    echo "Private Key: $KEY_FILE"
    echo "Certificate: $CERT_FILE"
else
    echo "Error generating certificate."
    exit 1
fi
