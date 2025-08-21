#!/bin/bash
# File: patch-kube-apiserver-audit.sh
# Purpose: Add audit logging flags to kube-apiserver static pod on all control-plane nodes

# List of control-plane nodes (replace with your hostnames or IPs)
CONTROL_PLANE_NODES=("cmvolk8devmaster01" "cmvolk8devmaster02" "cmvolk8devmaster03")

# Path to kube-apiserver manifest and audit-policy
MANIFEST_PATH="/etc/kubernetes/manifests/kube-apiserver.yaml"
AUDIT_POLICY_PATH="/etc/kubernetes/audit-policy.yaml"
AUDIT_LOG_PATH="/var/log/kubernetes/audit.log"

# Audit flags
AUDIT_FLAGS=(
  "--audit-policy-file=${AUDIT_POLICY_PATH}"
  "--audit-log-path=${AUDIT_LOG_PATH}"
  "--audit-log-maxage=30"
  "--audit-log-maxbackup=10"
  "--audit-log-maxsize=100"
)

# Ensure yq is installed locally
if ! command -v yq &> /dev/null; then
    echo "yq not found. Install yq before running this script."
    exit 1
fi

# Loop over all control-plane nodes
for NODE in "${CONTROL_PLANE_NODES[@]}"; do
    echo "=== Patching kube-apiserver on ${NODE} ==="

    # Backup manifest
    ssh "$NODE" "sudo cp ${MANIFEST_PATH} ${MANIFEST_PATH}.bak"

    # Copy audit-policy.yaml if it doesn't exist
    scp "$AUDIT_POLICY_PATH" "${NODE}:${AUDIT_POLICY_PATH}"

    # Append audit flags using yq
    ssh "$NODE" "sudo yq eval -i '
      .spec.containers[0].args += [
        \"${AUDIT_FLAGS[0]}\",
        \"${AUDIT_FLAGS[1]}\",
        \"${AUDIT_FLAGS[2]}\",
        \"${AUDIT_FLAGS[3]}\",
        \"${AUDIT_FLAGS[4]}\"
      ]
    ' ${MANIFEST_PATH}"

    echo "Patched kube-apiserver manifest on ${NODE}. kubelet will restart the pod automatically."
done

echo "✅ All control-plane nodes patched. Verify audit logs with:"
echo "   sudo tail -f /var/log/kubernetes/audit.log"
