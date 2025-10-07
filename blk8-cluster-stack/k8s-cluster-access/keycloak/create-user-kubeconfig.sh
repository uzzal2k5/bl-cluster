#!/bin/bash
# create-user-kubeconfig.sh
# Bash script to generate kubeconfig for Keycloak user using username/password
# Usage: ./create-user-kubeconfig.sh -u <username> -p <password> -c <context-name>

set -e

# -----------------------
# Configuration
# -----------------------
API_SERVER="https://cmk8sapi.banglalink.net:6443"
CA_DATA="LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSURCVENDQWUyZ0F3SUJBZ0lJZDRxWXhXMW15b1l3RFFZSktvWklodmNOQVFFTEJRQXdGVEVUTUJFR0ExVUUKQXhNS2EzVmlaWEp1WlhSbGN6QWVGdzB5TlRBNU1qUXdPRE15TURsYUZ3MHpOVEE1TWpJd09ETTNNRGxhTUJVeApFekFSQmdOVkJBTVRDbXQxWW1WeWJtVjBaWE13Z2dFaU1BMEdDU3FHU0liM0RRRUJBUVVBQTRJQkR3QXdnZ0VLCkFvSUJBUUMxcEVYa1JLdnNzOHZNbU0yVW5qOC82QkgxV0ltall6RVhEdWVnOEZVay9hN3Z1eUVtdzgya0o4S3IKcXh4OUZaVWQwZ2h3d0JMamJYZGVtRDZKQXlYanBWNVg3ZTlXWWs2VncxdXZNVDJqdUkxWm1qd1VkdVB1NERtNgpJZGdma3dtTTBuOURkVC9aeXBMV2JybVJ5NUdXK1NTUkI0SW05MGtnMWNVT1V3U1Evengzc1NUOTV6TFZhMEpjCjBvZ1BDK05oM2F5amJDazdESnRiMjlBcVZQT3c1YXQwWmkzSldsQ1NUalY5ZkVicTEyeHI4dUZTNHhjalFkcVQKYW8zMC9pMVNPVmNZekNKblp5MzNmYUNRalUwZGl4Sy8wMEZaQmU5ZEZkR2hHcVRsRm9NbGo2MStTNDRYUjJSNQpVa0ltVlJvWFdzeFlqeDd6T2xKYlQvNENHbXJ0QWdNQkFBR2pXVEJYTUE0R0ExVWREd0VCL3dRRUF3SUNwREFQCkJnTlZIUk1CQWY4RUJUQURBUUgvTUIwR0ExVWREZ1FXQkJSR0FpRHlHWXBQTWxwbkdMWm1GaUM0TklwZUxUQVYKQmdOVkhSRUVEakFNZ2dwcmRXSmxjbTVsZEdWek1BMEdDU3FHU0liM0RRRUJDd1VBQTRJQkFRQ202Z3lsSEw0TwpwVmJnM1VMUFZVV1E3M2VtQ3BOelE0bkFwQ3BKQjZoQXpHcHJ5dktncEViWUJWNG42bWJKY0c5MVJBcDdobjlGCkdtYkJ6eE1LOW8rN1djdER3dUxIWFo0d3J1dks3d20xNlpNdDYxY1N0SUthNUplOE1lYVZvR3FpdHN0dnBVMGQKcmhDSTZwaEJGbjBQemtrTmVJL1hGWElOb1dWdUoxbGV1T2lhUTRLdWx5WUVobzlDRTQ0TWRWQXBpNWJTOTlSSwpRTHkyUkVGdXF6OFhFMGVhbzdDN25sQ0FXdXJQb0I0WWU2cDJ4L2xNSlptRnZnb2xFSCtDdHJNMDl4RklXbG4wCk03a3ZrY0xXaEtxNlNqaXVHYnpKUGhlbTNncHB1TjF0aHJ2V2lzdWphL3o2a3E5SHpWVWdsV0hNMytDM3hUWUsKYTFydlI1dndXWThMCi0tLS0tRU5EIENFUlRJRklDQVRFLS0tLS0K"
REALM_URL="https://cmk8skclock.banglalink.net:8443/realms/banglalink-k8s"
CLIENT_ID="k8s-cmdr-client"
CLUSTER_NAME="kubernetes"
OUTPUT_KUBECONFIG="$HOME/.kube/config"

# -----------------------
# Parse CLI arguments
# -----------------------
while getopts "u:p:c:" opt; do
  case $opt in
    u) USERNAME="$OPTARG" ;;
    p) PASSWORD="$OPTARG" ;;
    c) CONTEXT_NAME="$OPTARG" ;;
    *) echo "Usage: $0 -u <username> -p <password> -c <context-name>"; exit 1 ;;
  esac
done

if [ -z "$USERNAME" ] || [ -z "$PASSWORD" ] || [ -z "$CONTEXT_NAME" ]; then
  echo "Error: username, password, and context name are required"
  echo "Usage: $0 -u <username> -p <password> -c <context-name>"
  exit 1
fi

# -----------------------
# Write kubeconfig using exec to fetch token dynamically
# -----------------------
cat > "$OUTPUT_KUBECONFIG" <<EOF
apiVersion: v1
kind: Config
clusters:
- name: $CLUSTER_NAME
  cluster:
    server: $API_SERVER
    certificate-authority-data: $CA_DATA

users:
- name: oidc
  user:
    exec:
      apiVersion: client.authentication.k8s.io/v1
      command: kubectl
      args:
      - oidc-login
      - get-token
      - --oidc-issuer-url=$REALM_URL
      - --oidc-client-id=$CLIENT_ID
      - --username=$USERNAME
      - --password=$PASSWORD
      interactiveMode: Never
      provideClusterInfo: false

contexts:
- name: $CONTEXT_NAME
  context:
    cluster: $CLUSTER_NAME
    user: oidc

current-context: $CONTEXT_NAME
EOF

kubectl config use-context $CONTEXT_NAME
echo "Kubeconfig generated at $OUTPUT_KUBECONFIG"
echo "You can now run: kubectl --context=$CONTEXT_NAME get pods -A"
