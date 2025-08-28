#!/bin/bash
# Enhanced Kubernetes Cluster Audit Script
# Author: Your Name
# Date: 2025-08-28
# Description: Full cluster audit including networking, registry, and firewall checks.

OUTPUT_DIR="./k8s-full-audit-$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUTPUT_DIR"

echo "Starting full Kubernetes cluster audit..."
echo "Output directory: $OUTPUT_DIR"
echo "---------------------------------"

# Function to check network connectivity
check_connectivity() {
    local host=$1
    local port=$2
    timeout 3 bash -c "cat < /dev/null > /dev/tcp/$host/$port" &>/dev/null
    if [[ $? -eq 0 ]]; then
        echo "OK"
    else
        echo "FAILED"
    fi
}

# 1. Cluster version and info
kubectl version --short > "$OUTPUT_DIR/cluster_version.txt"
kubectl cluster-info > "$OUTPUT_DIR/cluster_info.txt"

# 2. Nodes
kubectl get nodes -o wide > "$OUTPUT_DIR/nodes_status.txt"

# 3. Pods, Services, Deployments
kubectl get pods -A -o wide > "$OUTPUT_DIR/pods_status.txt"
kubectl get svc -A -o wide > "$OUTPUT_DIR/services.txt"
kubectl get deploy -A -o wide > "$OUTPUT_DIR/deployments.txt"

# 4. Events
kubectl get events -A --sort-by='.lastTimestamp' > "$OUTPUT_DIR/events.txt"

# 5. Node taints
kubectl get nodes -o json | jq '.items[] | {name: .metadata.name, taints: .spec.taints}' > "$OUTPUT_DIR/node_taints.json"

# 6. Component statuses
kubectl get componentstatuses > "$OUTPUT_DIR/component_status.txt"

# 7. Cluster roles and bindings
kubectl get clusterroles -o wide > "$OUTPUT_DIR/clusterroles.txt"
kubectl get clusterrolebindings -o wide > "$OUTPUT_DIR/clusterrolebindings.txt"

# 8. Namespaces
kubectl get ns -o wide > "$OUTPUT_DIR/namespaces.txt"

# 9. Storage
kubectl get sc -o wide > "$OUTPUT_DIR/storage_classes.txt"
kubectl get pv -o wide > "$OUTPUT_DIR/persistent_volumes.txt"
kubectl get pvc -A -o wide > "$OUTPUT_DIR/persistent_volume_claims.txt"

# 10. Networking checks
echo "[INFO] Performing NodePort & ClusterIP connectivity tests..."
for svc in $(kubectl get svc -A -o jsonpath='{range .items[*]}{.metadata.namespace}/{.metadata.name}{"\n"}{end}'); do
    ns=$(echo $svc | cut -d/ -f1)
    name=$(echo $svc | cut -d/ -f2)
    cluster_ip=$(kubectl get svc $name -n $ns -o jsonpath='{.spec.clusterIP}')
    ports=$(kubectl get svc $name -n $ns -o jsonpath='{range .spec.ports[*]}{.port}{" "}{end}')
    for port in $ports; do
        status=$(check_connectivity $cluster_ip $port)
        echo "$ns/$name $cluster_ip:$port $status" >> "$OUTPUT_DIR/network_checks.txt"
    done
done

# 11. Image registry reachability
echo "[INFO] Checking registry connectivity for container images..."
for image in $(kubectl get pods -A -o jsonpath='{..image}' | sort | uniq); do
    registry=$(echo $image | cut -d/ -f1)
    host=$(echo $registry | sed 's|https://||;s|http://||')
    port=443
    status=$(check_connectivity $host $port)
    echo "$image registry $host:$port $status" >> "$OUTPUT_DIR/registry_checks.txt"
done

# 12. Firewall / port checks for each node
echo "[INFO] Checking essential Kubernetes ports on each node..."
for node in $(kubectl get nodes -o jsonpath='{.items[*].status.addresses[?(@.type=="InternalIP")].address}'); do
    for port in 6443 2379 2380 10250 10255; do
        status=$(check_connectivity $node $port)
        echo "$node:$port $status" >> "$OUTPUT_DIR/firewall_checks.txt"
    done
done

echo "---------------------------------"
echo "Full Kubernetes cluster audit completed."
echo "All audit files are stored in: $OUTPUT_DIR"
