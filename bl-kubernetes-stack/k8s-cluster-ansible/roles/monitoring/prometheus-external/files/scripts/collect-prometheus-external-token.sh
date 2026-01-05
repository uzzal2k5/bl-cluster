#!/bin/bash
# Extract the token from an existing Secret for prometheus-external

NAMESPACE="kube-system"
SECRET_NAME="prometheus-external-sa-token"
OUTPUT_DIR="$HOME/k8s-config/prometheus"
OUTPUT_FILE="$OUTPUT_DIR/prometheus-token.txt"

# Ensure the output directory exists
mkdir -p "$OUTPUT_DIR"

# Check if the Secret exists
if ! /usr/local/bin/kubectl -n "$NAMESPACE" get secret "$SECRET_NAME" &> /dev/null; then
  echo "Error: Secret $SECRET_NAME not found in namespace $NAMESPACE"
  exit 1
fi

# Extract and decode the token, then save it to file
/usr/local/bin/kubectl -n "$NAMESPACE" get secret "$SECRET_NAME" -o jsonpath='{.data.token}' | base64 --decode > "$OUTPUT_FILE"

if [[ $? -eq 0 ]]; then
  echo "Token saved successfully to $OUTPUT_FILE"
else
  echo "Error: Failed to extract token from Secret $SECRET_NAME"
  exit 1
fi
