#!/usr/bin/env bash
# cilium-host-setup.sh
# Prepare Oracle Linux 9 host system for Cilium (with kube-proxy replacement)

set -euo pipefail

echo "[INFO] === Loading required kernel modules ==="
for module in bpfilter br_netfilter ip_tables ip6_tables nf_conntrack; do
    if ! lsmod | grep -q "^${module}"; then
        echo "[INFO] Loading module: $module"
        modprobe $module || echo "[WARN] Could not load $module"
    else
        echo "[INFO] Module already loaded: $module"
    fi
done

# Persist kernel modules across reboots
MODULES_CONF="/etc/modules-load.d/cilium.conf"
for module in br_netfilter bpfilter ip_tables ip6_tables nf_conntrack; do
    if ! grep -q "^${module}" "$MODULES_CONF" 2>/dev/null; then
        echo "[INFO] Adding $module to $MODULES_CONF"
        echo "$module" | tee -a "$MODULES_CONF" >/dev/null
    fi
done

echo "[INFO] === Writing sysctl settings for Cilium ==="
SYSCTL_CONF="/etc/sysctl.d/99-cilium.conf"
cat <<EOF | tee "$SYSCTL_CONF" >/dev/null
# Enable BPF JIT compiler
net.core.bpf_jit_enable=1
# Disable unprivileged BPF (for security)
kernel.unprivileged_bpf_disabled=1

# Enable IP forwarding
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1

# Needed for BPF NodePort & host-services
net.ipv4.conf.all.rp_filter = 0
net.ipv4.conf.default.rp_filter = 0

# Allow more connections
net.netfilter.nf_conntrack_max = 131072

## For direct routing / kube-proxy replacement
#net.ipv4.tcp_rmem = 4096 87380 134217728
#net.ipv4.tcp_wmem = 4096 65536 134217728
EOF

echo "[INFO] Applying sysctl settings..."
sysctl --system

echo "[INFO] === Ensuring BPF filesystem is mounted ==="
if ! mountpoint -q /sys/fs/bpf; then
    echo "[INFO] Mounting bpffs on /sys/fs/bpf"
    mount -t bpf bpffs /sys/fs/bpf
else
    echo "[INFO] bpffs already mounted"
fi

if ! grep -q "^bpffs\s\+/sys/fs/bpf" /etc/fstab; then
    echo "[INFO] Adding bpffs entry to /etc/fstab"
    echo "bpffs /sys/fs/bpf bpf defaults 0 0" | tee -a /etc/fstab >/dev/null
else
    echo "[INFO] bpffs entry already exists in /etc/fstab"
fi

echo "[INFO] === Verifying setup ==="
KERNEL_VERSION=$(uname -r)
echo " - Kernel version: $KERNEL_VERSION"
if [[ "$(uname -r | cut -d. -f1)" -lt 5 ]]; then
    echo "[WARN] Kernel < 5.4 detected. Some features may not work properly."
fi

echo " - Checking BPF filesystem:"
ls -ld /sys/fs/bpf || echo "[ERROR] /sys/fs/bpf not available"

echo " - Checking IP forwarding:"
sysctl net.ipv4.ip_forward

echo "[SUCCESS] Host is prepared for Cilium installation 🚀"
