#!/usr/bin/env bash
set -euo pipefail

# Ensure bpffs is mounted
if ! mountpoint -q /sys/fs/bpf; then
  echo "[INFO] Mounting bpffs on /sys/fs/bpf"
  mount -t bpf bpffs /sys/fs/bpf
else
  echo "[INFO] bpffs already mounted"
fi

# Ensure bpffs entry in /etc/fstab
if ! grep -q "^bpffs\s\+/sys/fs/bpf" /etc/fstab; then
  echo "[INFO] Adding bpffs entry to /etc/fstab"
  echo "bpffs /sys/fs/bpf bpf defaults 0 0" |  tee -a /etc/fstab
else
  echo "[INFO] bpffs entry already exists in /etc/fstab"
fi

# Load br_netfilter kernel module
if ! lsmod | grep -q "^br_netfilter"; then
  echo "[INFO] Loading br_netfilter module"
  modprobe br_netfilter
else
  echo "[INFO] br_netfilter module already loaded"
fi

# Ensure br_netfilter loads on boot
if ! grep -q "^br_netfilter" /etc/modules-load.d/cilium.conf 2>/dev/null; then
  echo "[INFO] Adding br_netfilter to /etc/modules-load.d/cilium.conf"
  echo "br_netfilter" | tee -a /etc/modules-load.d/cilium.conf
else
  echo "[INFO] br_netfilter already listed in /etc/modules-load.d/cilium.conf"
fi

echo "[SUCCESS] System prepared for Cilium"
