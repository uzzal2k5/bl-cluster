#!/bin/bash
set -e

ETCD_PKI_DIR=/etc/etcd/pki
NODES=("cmvolk8devmaster01.banglalink.net" "cmvolk8devmaster02.banglalink.net" "cmvolk8devmaster03.banglalink.net")

# Create PKI directory if not exists
mkdir -p "$ETCD_PKI_DIR"
chmod 700 "$ETCD_PKI_DIR"

## 1️⃣ Generate CA key and certificate (only if not exist)
#if [ ! -f "$ETCD_PKI_DIR/ca.crt" ]; then
#  echo "Generating CA..."
#  openssl genrsa -out "$ETCD_PKI_DIR/ca.key" 4096
#  openssl req -x509 -new -nodes -key "$ETCD_PKI_DIR/ca.key" -sha256 -days 3650 \
#    -out "$ETCD_PKI_DIR/ca.crt" -subj "/CN=etcd-ca"
#fi

# 2️⃣ Generate Peer certificates for each node
for NODE_CN in "${NODES[@]}"; do
  echo "Generating peer certificate for $NODE_CN..."
  openssl genrsa -out "$ETCD_PKI_DIR/$NODE_CN-peer.key" 4096
  openssl req -new -key "$ETCD_PKI_DIR/$NODE_CN-peer.key" -out "$ETCD_PKI_DIR/$NODE_CN-peer.csr" \
    -subj "/CN=$NODE_CN"
  openssl x509 -req -in "$ETCD_PKI_DIR/$NODE_CN-peer.csr" \
    -CA "$ETCD_PKI_DIR/ca.crt" -CAkey "$ETCD_PKI_DIR/ca.key" -CAcreateserial \
    -out "$ETCD_PKI_DIR/$NODE_CN-peer.crt" -days 365 -sha256
done

## 3️⃣ Generate Client certificate (only if not exist)
#if [ ! -f "$ETCD_PKI_DIR/client.crt" ]; then
#  echo "Generating client certificate..."
#  openssl genrsa -out "$ETCD_PKI_DIR/client.key" 4096
#  openssl req -new -key "$ETCD_PKI_DIR/client.key" -out "$ETCD_PKI_DIR/client.csr" \
#    -subj "/CN=etcd-client"
#  openssl x509 -req -in "$ETCD_PKI_DIR/client.csr" \
#    -CA "$ETCD_PKI_DIR/ca.crt" -CAkey "$ETCD_PKI_DIR/ca.key" -CAcreateserial \
#    -out "$ETCD_PKI_DIR/client.crt" -days 365 -sha256
#fi

# 4️⃣ Set permissions
chmod 644 "$ETCD_PKI_DIR"/*.crt
chmod 600 "$ETCD_PKI_DIR"/*.key
chown -R etcd:etcd "$ETCD_PKI_DIR"

echo "Certificates generated in $ETCD_PKI_DIR for nodes: ${NODES[*]}"
