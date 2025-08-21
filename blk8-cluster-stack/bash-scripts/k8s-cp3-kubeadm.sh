#!/usr/bin/env bash
#
# 3-node Kubernetes control plane (stacked etcd) bootstrapper using kubeadm
# Target OS: RHEL/OEL/Rocky/Alma 9.x (DNF-based). Adjust pkg manager bits for Debian if needed.
# Container runtime: containerd (systemd cgroups)
# Topology: Stacked etcd on each control-plane node (default kubeadm behavior)
# Networking: You provide a stable controlPlaneEndpoint (VIP or LB DNS/IP) and port 6443
#
# Usage:
#   1) Fill in the VARIABLES section below.
#   2) Ensure passwordless SSH from this machine to all nodes as $SSH_USER.
#   3) Run:  ./k8s-cp3-kubeadm.sh all
#      Or run individual phases: precheck | prep | init-first | join-others | cni | fetch-kubeconfig | status
#
# Notes:
#   - This script is idempotent-ish; re-running a phase should not break things but be cautious.
#   - Requires internet access to pull packages and CNI manifest (unless you swap in internal mirrors).
#   - For air‑gapped/corporate networks, point REPO_* vars to your mirrors and set CNI_URL accordingly.

set -euo pipefail
IFS=$'\n\t'

##########################
# >>> VARIABLES <<<
##########################
# SSH user for all nodes
SSH_USER="blkadmin"    # or "opc" / "ec2-user" / your admin user with sudo NOPASSWD

# Control-plane nodes (IP:HOSTNAME). Order matters: first entry becomes the bootstrap node.
CONTROL_PLANE_NODES=(
  "172.19.12.51:cmvolk8devmaster01.banglalink.net"
  "172.19.12.52:cmvolk8devmaster01.banglalink.net"
  "172.19.12.53:cmvolk8devmaster01.banglalink.net"
)

# Stable API endpoint (LB VIP or DNS) and port
CONTROL_PLANE_ENDPOINT_HOST="k8s-api.internal.local"  # can be VIP IP or DNS A record
CONTROL_PLANE_ENDPOINT_PORT=6443

# Kubernetes version (major.minor.patch). Must exist in repos.
K8S_VERSION="1.30.4"

# Pod/Service CIDRs (adjust to your network plan)
POD_CIDR="10.244.0.0/16"
SERVICE_CIDR="10.96.0.0/12"

# CNI manifest (default: Calico). Replace if you prefer Cilium or your own.
CNI_URL="https://raw.githubusercontent.com/projectcalico/calico/v3.27.3/manifests/calico.yaml"

# Optional: RPM repo override (example placeholders). Leave empty to use upstream/google SIG.
KUBE_REPO_BASE=""        # e.g., "http://repo.internal/kubernetes"
CONTAINERD_REPO_BASE=""  # e.g., "http://repo.internal/containerd"

##########################
# Derived values
##########################
FIRST_NODE_IP="$(echo "${CONTROL_PLANE_NODES[0]}" | cut -d: -f1)"
FIRST_NODE_HOST="$(echo "${CONTROL_PLANE_NODES[0]}" | cut -d: -f2)"
CP_ENDPOINT="${CONTROL_PLANE_ENDPOINT_HOST}:${CONTROL_PLANE_ENDPOINT_PORT}"

##########################
# Helpers
##########################

echo_b(){ printf "\n\033[1;34m▶ %s\033[0m\n" "$*"; }
echo_g(){ printf "\033[1;32m✓ %s\033[0m\n" "$*"; }
echo_r(){ printf "\033[1;31m✗ %s\033[0m\n" "$*"; }

run_remote(){
  local node_ip="$1"; shift
  ssh -o StrictHostKeyChecking=no -o BatchMode=yes "${SSH_USER}@${node_ip}" "$@"
}

scp_to(){
  local src="$1" dest_ip="$2" dest_path="$3"
  scp -o StrictHostKeyChecking=no -o BatchMode=yes "$src" "${SSH_USER}@${dest_ip}:${dest_path}"
}

require_cmd(){ command -v "$1" >/dev/null 2>&1 || { echo_r "Missing required command: $1"; exit 1; }; }

nodes_ip(){ for n in "${CONTROL_PLANE_NODES[@]}"; do echo "$n" | cut -d: -f1; done; }
nodes_host(){ for n in "${CONTROL_PLANE_NODES[@]}"; do echo "$n" | cut -d: -f2; done; }

##########################
# Prechecks
##########################
precheck(){
  echo_b "Prechecks"
  require_cmd ssh; require_cmd scp; require_cmd awk; require_cmd sed
  local count=${#CONTROL_PLANE_NODES[@]}
  [[ $count -eq 3 ]] || { echo_r "You must define exactly 3 control-plane nodes."; exit 1; }
  for entry in "${CONTROL_PLANE_NODES[@]}"; do
    local ip="${entry%%:*}" host="${entry##*:}"
    [[ -n "$ip" && -n "$host" ]] || { echo_r "Bad node entry: $entry"; exit 1; }
    echo_b "Checking SSH to $ip ($host)"
    run_remote "$ip" "echo \"ok from $(hostname)\""
  done
  echo_g "Prechecks OK"
}

##########################
# Node prep (OS tuning, packages, containerd, kube bits)
##########################
node_prep(){
  local ip host; echo_b "Preparing nodes"
  for entry in "${CONTROL_PLANE_NODES[@]}"; do
    ip="${entry%%:*}"; host="${entry##*:}"
    echo_b "Prep $ip ($host)"
    run_remote "$ip" bash -s <<'EOF'
set -euo pipefail
# Basic deps
if command -v dnf >/dev/null 2>&1; then
  PM=dnf
elif command -v yum >/dev/null 2>&1; then
  PM=yum
else
  echo "No dnf/yum found"; exit 1
fi

# Disable swap
swapoff -a || true
sed -ri 's/^(.*\sswap\s.*)$/#\1/' /etc/fstab || true

# Kernel modules
cat >/etc/modules-load.d/k8s.conf <<MODS
overlay
br_netfilter
ip_vs
ip_vs_rr
ip_vs_wrr
ip_vs_sh
nf_conntrack
MODS
modprobe overlay || true
modprobe br_netfilter || true
modprobe ip_vs || true
modprobe nf_conntrack || true

# Sysctl
cat >/etc/sysctl.d/99-kubernetes-cri.conf <<SYS
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
vm.overcommit_memory                = 1
SYS
sysctl --system

# Time sync
${PM} install -y chrony || true
systemctl enable --now chronyd || true

# Containerd
${PM} install -y containerd.io || ${PM} install -y containerd
mkdir -p /etc/containerd
containerd config default >/etc/containerd/config.toml
sed -ri 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
systemctl enable --now containerd

# Kubernetes repo (upstream if available)
if [ ! -f /etc/yum.repos.d/kubernetes.repo ]; then
  cat >/etc/yum.repos.d/kubernetes.repo <<'REPO'
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/v1.30/rpm/
enabled=1
gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/v1.30/rpm/repodata/repomd.xml.key
REPO
fi

# SELinux permissive (recommended for simplicity; fine-tune as needed)
if command -v setenforce >/dev/null 2>&1; then
  setenforce 0 || true
  sed -ri 's/^SELINUX=enforcing/SELINUX=permissive/' /etc/selinux/config || true
fi

# Install kubelet/kubeadm/kubectl
${PM} install -y kubelet kubeadm kubectl
systemctl enable kubelet
EOF
    # /EOF heredoc ends on local side

    # Set hostname and /etc/hosts entries
    run_remote "$ip" sudo hostnamectl set-hostname "$host"
    # Build /etc/hosts across all nodes
    hosts_line=""
    for e in "${CONTROL_PLANE_NODES[@]}"; do
      hip="${e%%:*}"; hname="${e##*:}"; hosts_line+="$hip $hname\n"; done
    run_remote "$ip" bash -c "'printf "%b" "$hosts_line" >> /etc/hosts'"
  done
  echo_g "Node preparation complete"
}

##########################
# Generate kubeadm-config.yaml locally and push to first node
##########################
make_config(){
  echo_b "Generating kubeadm-config.yaml"
  cat > /tmp/kubeadm-config.yaml <<YAML
apiVersion: kubeadm.k8s.io/v1beta4
kind: ClusterConfiguration
kubernetesVersion: v${K8S_VERSION}
clusterName: cluster.local
controlPlaneEndpoint: "${CP_ENDPOINT}"
networking:
  podSubnet: "${POD_CIDR}"
  serviceSubnet: "${SERVICE_CIDR}"
apiServer:
  extraArgs:
    authorization-mode: Node,RBAC
controllerManager: {}
scheduler: {}
---
apiVersion: kubeadm.k8s.io/v1beta4
kind: InitConfiguration
localAPIEndpoint:
  advertiseAddress: "${FIRST_NODE_IP}"
  bindPort: 6443
nodeRegistration:
  criSocket: unix:///var/run/containerd/containerd.sock
  kubeletExtraArgs:
    cgroup-driver: systemd
YAML
  scp_to /tmp/kubeadm-config.yaml "$FIRST_NODE_IP" /root/kubeadm-config.yaml
  echo_g "kubeadm-config.yaml staged on ${FIRST_NODE_IP}"
}

##########################
# kubeadm init on first node (stacked etcd auto)
##########################
init_first(){
  echo_b "Initializing cluster on ${FIRST_NODE_IP} (${FIRST_NODE_HOST})"
  run_remote "$FIRST_NODE_IP" sudo kubeadm init --config /root/kubeadm-config.yaml | tee /tmp/kubeadm-init.log
  # Setup kubeconfig for root on first node
  run_remote "$FIRST_NODE_IP" bash -s <<'EOF'
set -euo pipefail
mkdir -p $HOME/.kube
cp -f /etc/kubernetes/admin.conf $HOME/.kube/config
chown $(id -u):$(id -g) $HOME/.kube/config
EOF
  echo_g "kubeadm init completed on ${FIRST_NODE_HOST}"
}

##########################
# Join remaining control-plane nodes
##########################
join_others(){
  echo_b "Preparing join command for other control-plane nodes"
  # Upload certs to get certificate key
  CERT_KEY=$(run_remote "$FIRST_NODE_IP" sudo kubeadm init phase upload-certs --upload-certs | tail -n 1 | tr -d '\r')
  # Create a discovery token join command template
  JOIN_CMD=$(run_remote "$FIRST_NODE_IP" sudo kubeadm token create --print-join-command | tr -d '\r')
  # Convert it to control-plane join with cert key
  CP_JOIN_CMD="$JOIN_CMD --control-plane --certificate-key $CERT_KEY"
  echo_b "Control-plane join: $CP_JOIN_CMD"

  # Iterate nodes 2 and 3
  for entry in "${CONTROL_PLANE_NODES[@]:1}"; do
    ip="${entry%%:*}"; host="${entry##*:}"
    echo_b "Joining $ip ($host) to control-plane"
    run_remote "$ip" sudo $CP_JOIN_CMD
  done
  echo_g "All remaining control-plane nodes joined"
}

##########################
# Install CNI from first node
##########################
install_cni(){
  echo_b "Installing CNI from ${FIRST_NODE_HOST}: $CNI_URL"
  run_remote "$FIRST_NODE_IP" bash -s <<EOF
set -euo pipefail
kubectl --kubeconfig /etc/kubernetes/admin.conf apply -f "$CNI_URL"
EOF
  echo_g "CNI applied"
}

##########################
# Fetch kubeconfig locally (to this machine)
##########################
fetch_kubeconfig(){
  echo_b "Fetching admin.conf to ./admin.conf"
  scp_to "/etc/kubernetes/admin.conf" "$FIRST_NODE_IP" "/tmp/admin.conf.remote"
  scp -o StrictHostKeyChecking=no -o BatchMode=yes "${SSH_USER}@${FIRST_NODE_IP}:/etc/kubernetes/admin.conf" ./admin.conf
  echo_g "Kubeconfig saved at ./admin.conf (use: kubectl --kubeconfig ./admin.conf get nodes)"
}

##########################
# Quick status checks
##########################
status(){
  echo_b "Cluster status (from first node)"
  run_remote "$FIRST_NODE_IP" bash -s <<'EOF'
set -euo pipefail
kubectl --kubeconfig /etc/kubernetes/admin.conf get nodes -o wide || true
kubectl --kubeconfig /etc/kubernetes/admin.conf -n kube-system get pods -o wide || true
EOF
}

##########################
# CLI dispatcher
##########################
case "${1:-}" in
  precheck) precheck ;;
  prep) precheck; node_prep ;;
  make-config) precheck; make_config ;;
  init-first) precheck; make_config; init_first ;;
  join-others) precheck; join_others ;;
  cni) precheck; install_cni ;;
  fetch-kubeconfig) precheck; fetch_kubeconfig ;;
  status) precheck; status ;;
  all)
    precheck
    node_prep
    make_config
    init_first
    join_others
    install_cni
    fetch_kubeconfig
    status
    ;;
  *)
    cat <<USAGE
Usage: $0 [command]
  precheck         - verify SSH access and inputs
  prep             - tune OS, install containerd+kube packages
  make-config      - create and push kubeadm-config.yaml to first node
  init-first       - run kubeadm init on first node
  join-others      - join the remaining control-plane nodes
  cni              - install the chosen CNI plugin
  fetch-kubeconfig - copy admin.conf locally
  status           - basic cluster status
  all              - run everything in order

Edit the VARIABLES section at the top before running.
USAGE
    exit 1
    ;;
 esac
