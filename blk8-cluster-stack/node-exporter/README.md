To integrate Node Exporter with your Kubernetes cluster, the recommended method is to deploy it as a DaemonSet, so it runs on every node and collects host-level metrics (CPU, memory, disk, etc.). These metrics can then be scraped by Prometheus.

✅ Prerequisites
 - A running Kubernetes cluster.
 - Prometheus (if not installed, you can install it using the kube-prometheus-stack Helm chart).
 - kubectl access.

