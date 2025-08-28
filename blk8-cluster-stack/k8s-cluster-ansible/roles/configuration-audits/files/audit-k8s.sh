#!/bin/bash
# Kubernetes Cluster Audit Script
# Author: Your Name
# Date: 2025-08-28
# Description: Audits cluster nodes, pods, services, deployments, events, and kubelet/API server status.

OUTPUT_DIR="./k8s-audit-$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUTPUT_DIR"

echo "Starting Kubernetes cluster audit..."
echo "Output directory: $OUTPUT_DIR"
echo "---------------------------------"

# 1. Cluster version
echo "[INFO] Gathering cluster version..."
kubectl version --short > "$OUTPUT_DIR/cluster_version.txt"

# 2. Cluster info
echo "[INFO] Gathering cluster info..."
kubectl cluster-info > "$OUTPUT_DIR/cluster_info.txt"

# 3. Nodes overview
echo "[INFO] Gathering nodes status..."
kubectl get nodes -o wide > "$OUTPUT_DIR/nodes_status.txt"

# 4. Pods overview
echo "[INFO] Gathering all pods..."
kubectl get pods -A -o wide > "$OUTPUT_DIR/pods_status.txt"

# 5. Services overview
echo "[INFO] Gathering all services..."
kubectl get svc -A -o wide > "$OUTPUT_DIR/services.txt"

# 6. Deployments overview
echo "[INFO] Gathering all deployments..."
kubectl get deploy -A -o wide > "$OUTPUT_DIR/deployments.txt"

# 7. ReplicaSets overview
echo "[INFO] Gathering all replicasets..."
kubectl get rs -A -o wide > "$OUTPUT_DIR/replicasets.txt"

# 8. StatefulSets overview
echo "[INFO] Gathering all statefulsets..."
kubectl get sts -A -o wide > "$OUTPUT_DIR/statefulsets.txt"

# 9. DaemonSets overview
echo "[INFO] Gathering all daemonsets..."
kubectl get ds -A -o wide > "$OUTPUT_DIR/daemonsets.txt"

# 10. Jobs and CronJobs
echo "[INFO] Gathering all jobs and cronjobs..."
kubectl get jobs -A -o wide > "$OUTPUT_DIR/jobs.txt"
kubectl get cronjobs -A -o wide > "$OUTPUT_DIR/cronjobs.txt"

# 11. ConfigMaps
echo "[INFO] Gathering all configmaps..."
kubectl get configmaps -A -o wide > "$OUTPUT_DIR/configmaps.txt"

# 12. Secrets (names only, not values)
echo "[INFO] Gathering all secrets (names only)..."
kubectl get secrets -A -o wide > "$OUTPUT_DIR/secrets.txt"

# 13. Events
echo "[INFO] Gathering cluster events..."
kubectl get events -A --sort-by='.lastTimestamp' > "$OUTPUT_DIR/events.txt"

# 14. Node taints
echo "[INFO] Gathering node taints..."
kubectl get nodes -o json | jq '.items[] | {name: .metadata.name, taints: .spec.taints}' > "$OUTPUT_DIR/node_taints.json"

# 15. Kubelet and API server health
echo "[INFO] Checking cluster components health..."
kubectl get componentstatuses > "$OUTPUT_DIR/component_status.txt"

# 16. Cluster roles and bindings
echo "[INFO] Gathering cluster roles and bindings..."
kubectl get clusterroles -o wide > "$OUTPUT_DIR/clusterroles.txt"
kubectl get clusterrolebindings -o wide > "$OUTPUT_DIR/clusterrolebindings.txt"

# 17. Namespaces
echo "[INFO] Listing all namespaces..."
kubectl get ns -o wide > "$OUTPUT_DIR/namespaces.txt"

# 18. Storage classes
echo "[INFO] Listing all storage classes..."
kubectl get sc -o wide > "$OUTPUT_DIR/storage_classes.txt"

# 19. Persistent Volumes
echo "[INFO] Listing all persistent volumes..."
kubectl get pv -o wide > "$OUTPUT_DIR/persistent_volumes.txt"

# 20. Persistent Volume Claims
echo "[INFO] Listing all PVCs..."
kubectl get pvc -A -o wide > "$OUTPUT_DIR/persistent_volume_claims.txt"

echo "---------------------------------"
echo "Kubernetes cluster audit completed."
echo "All audit files are stored in: $OUTPUT_DIR"
