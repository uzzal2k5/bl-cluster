#!/bin/bash
set -e

echo "=== Step 1: Checking required BPF modules ==="
MODULES=("cls_bpf" "act_bpf" "cls_cgroup" "act_cgroup")
for mod in "${MODULES[@]}"; do
    if [ -f "/lib/modules/$(uname -r)/kernel/net/sched/${mod}.ko" ]; then
        echo "Module $mod exists."
    else
        echo "Module $mod NOT FOUND!"
    fi
done

echo
echo "=== Step 2: Loading required BPF modules ==="
for mod in "${MODULES[@]}"; do
    if lsmod | grep -q "^$mod"; then
        echo "Module $mod already loaded."
    else
        if [ -f "/lib/modules/$(uname -r)/kernel/net/sched/${mod}.ko" ]; then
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
echo "=== BPF / Cilium readiness check complete ==="
