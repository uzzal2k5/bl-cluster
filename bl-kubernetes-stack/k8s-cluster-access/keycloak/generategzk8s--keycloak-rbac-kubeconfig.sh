#!/bin/bash
# generate-keycloak-rbac-kubeconfig.sh
# -------------------------------------------------------------------------
# kubeconfig-template.sh
# Purpose  : Generate namespace-specific [oidc] kubeconfig using CA certificate
# Author   : MD SHAFIQUL ISLAM (Uzzal)
# Email    : uzzal2k5@gmail.com
# Mobile   : +880-1715519132
# Company: Banglalink
# Signature: 1a2b3c4d-5678-90ef-gh12-ijkl34567890
# Version  : 1.1
# Created: 2025-09-02
# -------------------------------------------------------------------------
# Usage:
# 1. Update Configuration As per Environment
# 2. Run : ./create-user-kubeconfig.sh -u <username> -p <password> -c <context-name> -n <namespace>

set -euo pipefail

# -----------------------
# Configuration
# -----------------------
NAMESPACE="default"
API_SERVER="https://gzk8sapi.banglalink.net:6443"
CA_DATA="LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSUZDekNDQXZPZ0F3SUJBZ0lVZWwyZU1RSUJtcGducWF0ZXIwbzVzNEdjTWpzd0RRWUpLb1pJaHZjTkFRRUwKQlFBd0ZURVRNQkVHQTFVRUF3d0thM1ZpWlhKdVpYUmxjekFlRncweU5qQXhNRGN3T0RNMU16SmFGdzB6TmpBeApNRFV3T0RNMU16SmFNQlV4RXpBUkJnTlZCQU1NQ210MVltVnlibVYwWlhNd2dnSWlNQTBHQ1NxR1NJYjNEUUVCCkFRVUFBNElDRHdBd2dnSUtBb0lDQVFEWkhCMXRJNEpvSnNhM2tucWU3cldXYm95WTRhTE1vWFVFalBFTzRYblIKTFRUWTRzeGhMNkhIRVVFYlU4MXZTNjA2enFRellzOVgvVnBRSUV4T2FTdTNNQWVrK3FrYkVuUWN4aHp0dHBTZwpKZ0hFdU1HT28xRUtKUWlGNTN4R1ZMVTdqblZ2REFRdGhzdzRlOHBpY05kOUo2a0xNN1ViU3VFcEJwZnlXVkltClFIZmJTR1hFb291eHB1aU96Tk0xaGdOZzVzVUNuWnVaVnZieFB0eThMWExWNCt5VHlqTHIxTGdJOE9QZmI2QSsKNmNRWEVmNm1LUGRyVGZDYUJJZS9RaXl1UUV5bDRWQi9ibEZpckpkR1JtME1XOUttZkRhSTg2Mk1hNUIzcDJqYwphVTRPU3FabmNIcE9HN3gxaTl3elRjZmtLRHRabTFsVU5GeG5IT0M1WC9lenlCTjc3NlArQmltYWNpVFhUaFpXClJwdzVJbDkwa2p2R2k5Yy9UM0svdEdPalM2cU96VkJ4WmdKM1BqUVdpdnZUTHJscVBEdmg1RjljRVZOVEFJR0MKaWhJVWEzZVhBZzlKRjl4NTY5NWNEVnZablZOa3AwOVB2cExvdU45M3diaTZKZWNGNk9aNFJzd0JIbzcvaDJrYgo3YlBFZXNQRm8yR3RXZmVBUXZjOERJOE1tZWpYSkx2K2VuelV5d3Y0cE9uWFB5eGwvSkhmeUFiZnhaMzAwc2ZRClk0djlTLzdQalVZdytsQ3hMa3p0VWZ5WUJjK1loalVRZkp3aHI0R3ZWR2RrRmV6ZFV2aHdxbXp4YnU3M0dpZ1IKSWhIL2E1akN6eGRPVTlrMDhGTEExMkJnNXJmZ3ZNR2dmNHdRVXh5MnlibkZ0N0x3TXJJc0d3Y1IxMUk1dGYvTQpUUUlEQVFBQm8xTXdVVEFkQmdOVkhRNEVGZ1FVOHN0SGFOQ0FoSXlsSEMvQklVdnR2emc4Nkk4d0h3WURWUjBqCkJCZ3dGb0FVOHN0SGFOQ0FoSXlsSEMvQklVdnR2emc4Nkk4d0R3WURWUjBUQVFIL0JBVXdBd0VCL3pBTkJna3EKaGtpRzl3MEJBUXNGQUFPQ0FnRUFXeTdQZm9vQzJ3YWZjTExZc1p6OUdxcUJOUE9CMEkzQ2phZjdOb1VyS1o5bwpDSEptd2VwMGRiUGhsbjhhb1ZIeDdSZHRuelpQVFA1RUpzYkFFTUcyWmhvM1FqcXNxSU5WRzVHSldqRDdsc0tJCjJBNzVHWFFEOCtNZDRBbXpZdGk5TnBVaVpaeUZKZDBsS1BJaVdXYW81UzIrVGNSYmtJLzI3R0pjRWtRdWxENFAKQnNSK3J0bm5oSHdMZDZKM0hnNjd4UldQREVXYVpTcjluVWR5b3d1SGhqdHVzTjBocU92WEQ5WWZrTEVET3dKdQo3OG5uWEl0SEFkSEpxbVByWlJGSkRUMG5qWDNocmVOQ1ZCUUlpSkE4bFpDOE1aMk9tWm9IYVdWcFlINUU0YyttCnU3YUVSajN4am8xSG04LysxZEpnTW5wV2d5SXhDZnV2elBPSkYwYkxLTFNHK1hubmJrdlhCR3I4RTJCVW9OYmkKbjMxdXE5amxXQlRpRHprK1UwT05aeTZXR3g5M3JPK3hRa1JTb2JWdnQ1SGdvcHAwN2Z0ZFpLKzhtQldMakpBRQpMZEZsY0xscXNoVjZ4TUorMHluQ2dOZUNSUHpzcytrV21vN3JBOTgxaG9QSmtNQm5CdWUwUnp5YXFoTEtDSFQxClAyU2Z5WE9RM0xQSWFCRU16T1B1N2Z3NjU3MElaMDgrYXpIc0NhcnVod1BHenhDT2dMcmcxQitSWVB3R3NwL3EKQ2REN0FiaG1jV2JMaEtFTTh5aWxROW9wZmg5SXN0MjZyKzJjZVgvbzU4U2IwNUFnMFVDRDNIaVRpaFllaXRIRAorVmZ6VzBPUngra3A2ZkdMSzVBT05lVXRIWmRWV3V3cWg3Zis3V1VQTWRtRGw1ZUQxb3lFTGhMOElCUGMyOXc9Ci0tLS0tRU5EIENFUlRJRklDQVRFLS0tLS0K"
REALM_URL="https://cmk8skclock.banglalink.net:8443/realms/banglalink-k8s"
CLIENT_ID="k8s-cmdr-client"
CLUSTER_NAME="kubernetes"

# Default output kubeconfig file (do not overwrite the main config by default)
OUTPUT_KUBECONFIG="${HOME}/.kube/${CLUSTER_NAME}-${USERNAME}.config"
mkdir -p "$(dirname "$OUTPUT_KUBECONFIG")"

# -----------------------
# Parse CLI arguments
# -----------------------
while getopts "u:p:c:n:o:" opt; do
  case $opt in
    u) USERNAME="$OPTARG" ;;
    p) PASSWORD="$OPTARG" ;;
    c) CONTEXT_NAME="$OPTARG" ;;
    n) NAMESPACE="$OPTARG" ;;
    o) OUTPUT_KUBECONFIG="$OPTARG" ;;
    *) echo "Usage: $0 -u <username> -p <password> -c <context-name> -n <namespace> [-o <output-kubeconfig>]"; exit 1 ;;
  esac
done

if [ -z "${USERNAME:-}" ] || [ -z "${PASSWORD:-}" ] || [ -z "${CONTEXT_NAME:-}" ] || [ -z "${NAMESPACE:-}" ]; then
  echo "Error: username, password, context name, and namespace are required"
  exit 1
fi

# -----------------------
# Generate kubeconfig dynamically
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
    namespace: $NAMESPACE

current-context: $CONTEXT_NAME
EOF

# -----------------------
# Set the new context as current
# -----------------------
kubectl --kubeconfig="$OUTPUT_KUBECONFIG" config use-context "$CONTEXT_NAME"

echo "Kubeconfig generated at $OUTPUT_KUBECONFIG"
echo "You can now run: kubectl --kubeconfig=$OUTPUT_KUBECONFIG get pods -n $NAMESPACE"
