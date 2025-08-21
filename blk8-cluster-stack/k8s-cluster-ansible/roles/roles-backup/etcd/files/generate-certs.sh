#!/bin/bash
set -e

CERT_DIR=$1
CONFIG_FILE=$2
CLUSTER_HOSTS=("${@:3}")

mkdir -p $CERT_DIR

# Generate CA
openssl genrsa -out $CERT_DIR/ca.key 4096
openssl req -x509 -new -nodes -key $CERT_DIR/ca.key -subj "/CN=etcd-ca" -days 3650 -out $CERT_DIR/ca.crt

# Generate peer certificates
for HOST in "${CLUSTER_HOSTS[@]}"; do
    openssl genrsa -out $CERT_DIR/peer.key 4096
    openssl req -new -key $CERT_DIR/peer.key -subj "/CN=${HOST}" -out $CERT_DIR/peer.csr -config $CONFIG_FILE
    openssl x509 -req -in $CERT_DIR/peer.csr -CA $CERT_DIR/ca.crt -CAkey $CERT_DIR/ca.key -CAcreateserial -out $CERT_DIR/peer.crt -days 365
done

# Generate server certificates
openssl genrsa -out $CERT_DIR/server.key 4096
openssl req -new -key $CERT_DIR/server.key -subj "/CN=etcd-server" -out $CERT_DIR/server.csr -config $CONFIG_FILE
openssl x509 -req -in $CERT_DIR/server.csr -CA $CERT_DIR/ca.crt -CAkey $CERT_DIR/ca.key -CAcreateserial -out $CERT_DIR/server.crt -days 365

# Generate client certificates
openssl genrsa -out $CERT_DIR/client.key 4096
openssl req -new -key $CERT_DIR/client.key -subj "/CN=etcd-client" -out $CERT_DIR/client.csr -config $CONFIG_FILE
openssl x509 -req -in $CERT_DIR/client.csr -CA $CERT_DIR/ca.crt -CAkey $CERT_DIR/ca.key -CAcreateserial -out $CERT_DIR/client.crt -days 365
