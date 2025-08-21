#!/usr/bin/env bash
set -euo pipefail

ELK_VERSION="8.13.4"
CERT_DIR="./certs"
CERT_CONFIG="./certificates.yml"
ZIP_BUNDLE="$CERT_DIR/bundle.zip"

# Create cert directory
mkdir -p "$CERT_DIR"

# Generate certs using Elasticsearch container
echo "📦 Generating TLS certificates..."
docker run --rm -v "$PWD:$PWD" -w "$PWD" docker.elastic.co/elasticsearch/elasticsearch:$ELK_VERSION \
  bin/elasticsearch-certutil cert --silent --pem \
  --in "$CERT_CONFIG" --out "$ZIP_BUNDLE"

# Unzip bundle
echo "🗂️ Extracting certificates..."
unzip -o "$ZIP_BUNDLE" -d "$CERT_DIR"

# Start Docker Compose
echo "🚀 Starting secure ELK stack..."
docker-compose -f docker-compose.secure.yml up -d

echo "✅ ELK stack deployed with TLS and security enabled!"
echo "🔐 Default credentials: elastic / changeme (reset recommended)"
