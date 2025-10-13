#!/bin/bash
#How it works
#- Detects the current kernel version automatically.
#- Checks all critical BPF modules.
#- If modules are missing, prompts the user to install UEK ML interactively.
#- Loads all available modules.
#- Verifies essential eBPF program types.
#- Ensures /sys/fs/bpf is mounted.
#- Provides a clear summary at the end.
set -e

echo "=== Step 0: Detecting current kernel version ==="
CURRENT_KERNEL=$(uname -r)
echo "Current kernel: $CURRENT_KERNEL"

# Required BPF modules
MODULES=("cls_bpf" "act_bpf" "cls_cgroup" "act_cgroup")
MISSING_MODULES=()

echo
echo "=== Step 1: Checking required BPF modules ==="
for mod in "${MODULES[@]}"; do
    if [ -f "/lib/modules/$CURRENT_KERNEL/kernel/net/sched/${mod}.ko" ]; then
        echo "Module $mod exists."
    else
        echo "Module $mod NOT FOUND!"
        MISSING_MODULES+=($mod)
    fi
done

# Suggest or trigger UEK ML install if modules are missing
if [ ${#MISSING_MODULES[@]} -gt 0 ]; then
    echo
    echo "⚠️  Some required BPF modules are missing: ${MISSING_MODULES[*]}"
    read -p "Do you want to install UEK ML kernel automatically? [y/N]: " yn
    if [[ "$yn" =~ ^[Yy]$ ]]; then
        echo "Installing UEK ML kernel..."
        yum install -y kernel-uek-ml kernel-uek-ml-devel
        echo "Installation complete. Please reboot into the new kernel and re-run this script."
        exit 0
    else
        echo "You chose not to install UEK ML. Some Cilium features may not work."
    fi
fi

echo
echo "=== Step 2: Loading available BPF modules ==="
for mod in "${MODULES[@]}"; do
    if lsmod | grep -q "^$mod"; then
        echo "Module $mod already loaded."
    else
        if [ -f "/lib/modules/$CURRENT_KERNEL/kernel/net/sched/${mod}.ko" ]; then
            echo "Loading module $mod..."
            modprobe $mod
        else
            echo "Skipping $mod: module file not found."
        fi
    fi
done

echo
echo "=== Step 3: Verifying required eBPF program types ==="
REQUIRED_PROGS=("prog_type_socket_filter" "prog_type_cgroup_skb" "prog_type_cgroup_sock")
for prog in "${REQUIRED_PROGS[@]}"; do
    status=$(bpftool feature | grep "$prog" | awk '{print $2}')
    if [ "$status" == "YES" ]; then
        echo "$prog: YES"
    else
        echo "$prog: MISSING"
    fi
done

echo
echo "=== Step 4: Verifying /sys/fs/bpf mount ==="
if mount | grep -q "/sys/fs/bpf"; then
    echo "/sys/fs/bpf is already mounted."
else
    echo "Mounting /sys/fs/bpf..."
    mkdir -p /sys/fs/bpf
    mount -t bpf bpf /sys/fs/bpf
fi

echo
echo "=== ✅ Cilium readiness check complete ==="
if [ ${#MISSING_MODULES[@]} -eq 0 ]; then
    echo "Your system appears fully Cilium-ready."
else
    echo "Some modules are still missing. Cilium may have limited functionality."
fi
