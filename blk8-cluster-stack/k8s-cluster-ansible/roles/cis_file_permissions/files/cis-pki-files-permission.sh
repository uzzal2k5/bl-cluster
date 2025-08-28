#!/bin/bash
# Script to set permissions for Kubernetes PKI files

PKI_DIR="/etc/kubernetes/pki"

# Find all .key and .crt files recursively
find "$PKI_DIR" -type f \( -name "*.key" -o -name "*.crt" \) | while read -r file; do
    if [[ "$file" == *.key ]]; then
        chmod 600 "$file"
        chown root:root "$file"
        echo "Set 600 permissions for key: $file"
    elif [[ "$file" == *.crt ]]; then
        chmod 644 "$file"
        chown root:root "$file"
        echo "Set 644 permissions for certificate: $file"
    fi
done

echo "All permissions applied successfully."
