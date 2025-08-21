Now write a placybook to configure  production-style kubeadm setup you can drop into your repo.
It assumes:

Kubernetes packages (kubeadm, kubelet, kubectl) are already installed on all nodes.
Control Plance Loadbalcer already configure with VIP and inventory group control_plane_lb

etcd is already configured (inside kube_control_plane node using inventory group etcd_cluster ).

You have inventory groups: kube_control_plane with 3 hosts and kube_worker_node with 4 hosts and control_plane_lb with 2 hosts. LB Have VIP

Container runtime is already set up (e.g., containerd).
configure kube-proxy along with kubeadm setup role
It includes playbook, role (tasks/handlers/templates/vars/files/scripts), tags, and is idempotent.
Consider OEL9 as OS. No static values. Define all require variables
Use blkadmin sudo user



✅ Features Summary

VIP check + control-plane health check before init/join

Dynamic kubeadm token generation for CP and workers

Automatic retries for worker join

Kube-proxy configured in ipvs mode

Cilium installed automatically

Fully idempotent and OEL9-compatible

Tagged for selective execution

Allow Reset, ask reset password. I mean lock rest with a password


✅ Fixes & Improvements
Removed duplicate init logic and combined all first CP init steps.

Ensured idempotency: creates: prevents re-initialization.

Standardized module prefixes (ansible.builtin).

Grouped related tasks logically: config render → first CP init → kubeconfig → join commands.

Consistent tags for easy selective execution.

Clean delegation & set_fact for publishing join commands.

Safe for multiple control-plane and worker nodes.