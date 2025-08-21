# Add kubectl autocomplete & KUBECONFIG
export KUBECONFIG=/etc/kubernetes/admin.conf
source <(kubectl completion bash) 2>/dev/null || true
complete -F __start_kubectl kubectl 2>/dev/null || true


# kubectl quality-of-life
export KUBECONFIG=/etc/kubernetes/admin.conf
source <(kubectl completion bash) 2>/dev/null || true
complete -F __start_kubectl kubectl 2>/dev/null || true
