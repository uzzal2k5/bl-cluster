#!/usr/bin/env bash
set -euo pipefail
swapoff -a || true
kubeadm reset -f
rm -rf /etc/cni/net.d/* || true
ip link delete cni0 2>/dev/null || true
ip link delete flannel.1 2>/dev/null || true


#!/usr/bin/env bash
set -euo pipefail
swapoff -a || true
kubeadm reset -f
rm -rf /etc/cni/net.d/* || true
ip link delete cni0 2>/dev/null || true
ip link delete flannel.1 2>/dev/null || true
