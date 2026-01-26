    # kubectl apply -f https://raw.githubusercontent.com/kubernetes/dashboard/v2.7.0/aio/deploy/recommended.yaml
# 
    - registry.k8s.io/metrics-server/metrics-server:v0.8.0
    - kubernetesui/metrics-scraper:v1.0.8


Componenets:
 - dashboard-metrics-scraper
 - metrics-server
 - kubernetes-dashboard
