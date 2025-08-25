#!/bin/bash
set -euo pipefail

# List of DNS names
DOMAINS=(
  "idpdev.banglalink.net"
  "portainerdev.banglalink.net"
  "grafanadev.banglalink.net"
  "kibanadev.banglalink.net"
  "jenkinsdev.banglalink.net"
  "prometheusdev.banglalink.net"
  "esdev.banglalink.net"
  "logstashdev.banglalink.net"
  "filebeatdev.banglalink.net"
)

# Directory to store generated certs/keys
OUTDIR="./certs"
mkdir -p "$OUTDIR"

# Certificate validity in days
VALID_DAYS=365

for domain in "${DOMAINS[@]}"; do
    echo "=== Generating key, CSR, and self-signed cert for $domain ==="

    KEYFILE="$OUTDIR/$domain.key"
    CSRFILE="$OUTDIR/$domain.csr"
    CRTFILE="$OUTDIR/$domain.crt"
    CNF="$OUTDIR/$domain.cnf"

    # Create OpenSSL config with SANs
    cat > "$CNF" <<EOF
[ req ]
default_bits       = 2048
prompt             = no
default_md         = sha256
req_extensions     = req_ext
distinguished_name = dn

[ dn ]
CN = $domain

[ req_ext ]
subjectAltName = @alt_names

[ alt_names ]
DNS.1 = $domain
EOF

    # Generate private key
    openssl genrsa -out "$KEYFILE" 2048

    # Generate CSR
    openssl req -new -key "$KEYFILE" -out "$CSRFILE" -config "$CNF"

    # Generate self-signed cert
    openssl x509 -req -in "$CSRFILE" -signkey "$KEYFILE" \
        -out "$CRTFILE" -days $VALID_DAYS -extfile "$CNF" -extensions req_ext

    echo "Generated:"
    echo "  Key:  $KEYFILE"
    echo "  CSR:  $CSRFILE"
    echo "  Cert: $CRTFILE"
    echo
done

echo "✅ All keys, CSRs, and certs generated in $OUTDIR/"
