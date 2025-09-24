#!/usr/bin/env bash
set -euo pipefail

# Full paths
KUBECTL="/usr/local/bin/kubectl"
CILIUM_CLI="/usr/local/bin/cilium"
NAMESPACE="kube-system"

# Resources to delete
resources=(
    "configmap/cilium-config"
    "daemonset/cilium"
    "deployment/cilium-operator"
    "svc/hubble-relay"
    "svc/hubble-metrics"
    "svc/hubble-ui"
    "deployment/hubble-relay"
    "deployment/hubble-ui"
)

echo "[INFO] Checking if Cilium is installed via CLI..."
if $CILIUM_CLI status --wait >/dev/null 2>&1; then
    echo "[INFO] Uninstalling Cilium using CLI..."
    $CILIUM_CLI uninstall --wait
else
    echo "[INFO] Cilium CLI does not detect an active installation."
fi

echo "[INFO] Cleaning up leftover resources..."
for res in "${resources[@]}"; do
    echo "[INFO] Deleting $res..."
    $KUBECTL -n "$NAMESPACE" delete "$res" --ignore-not-found
done

echo "[INFO] Deleting remaining Cilium pods..."
$KUBECTL -n "$NAMESPACE" delete pods -l k8s-app=cilium --force --grace-period=0 --ignore-not-found

echo "[INFO] Removing Cilium CRDs..."
$CILIUM_CLI uninstall crds || true

echo "[INFO] Waiting for Cilium pods to terminate..."
$KUBECTL -n "$NAMESPACE" wait pod -l k8s-app=cilium --for=delete --timeout=60s || true

echo "[INFO] Cilium has been reset successfully!"
echo "[INFO] To reinstall Cilium, run:"
echo "       $CILIUM_CLI install --version <VERSION> --namespace $NAMESPACE"
