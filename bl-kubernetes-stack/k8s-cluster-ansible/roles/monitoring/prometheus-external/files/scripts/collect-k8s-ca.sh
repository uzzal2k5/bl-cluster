#!/bin/bash
# Extract the Kubernetes cluster CA certificate for Prometheus

OUTPUT_DIR="$HOME/k8s-config/prometheus"
OUTPUT_FILE="$OUTPUT_DIR/k8s-ca.crt"

# Ensure the output directory exists
mkdir -p "$OUTPUT_DIR"

# Extract the certificate-authority-data from current kubeconfig
CA_DATA=$(/usr/local/bin/kubectl config view --raw --minify --flatten -o jsonpath='{.clusters[0].cluster.certificate-authority-data}')

if [[ -z "$CA_DATA" ]]; then
  echo "Error: Unable to find cluster CA data in kubeconfig"
  exit 1
fi

# Decode the base64 CA data and save to file
echo "$CA_DATA" | base64 --decode > "$OUTPUT_FILE"

if [[ $? -eq 0 ]]; then
  echo "Cluster CA certificate saved successfully to $OUTPUT_FILE"
else
  echo "Error: Failed to save CA certificate"
  exit 1
fi
