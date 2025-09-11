#!/usr/bin/env python3
import json
import time
from prometheus_client import start_http_server, Gauge

# Path to your merged CIS JSON report
JSON_REPORT_FILE = "/path/to/cluster-cis-report.json"

# Prometheus metrics definitions
cluster_total_checks = Gauge("cis_cluster_total_checks", "Total CIS checks across cluster")
cluster_passed_checks = Gauge("cis_cluster_passed_checks", "Passed CIS checks across cluster")
cluster_failed_checks = Gauge("cis_cluster_failed_checks", "Failed CIS checks across cluster")
cluster_compliance_percent = Gauge("cis_cluster_compliance_percent", "Compliance percentage across cluster")

host_total_checks = Gauge("cis_host_total_checks", "Total CIS checks per host", ["host"])
host_passed_checks = Gauge("cis_host_passed_checks", "Passed CIS checks per host", ["host"])
host_failed_checks = Gauge("cis_host_failed_checks", "Failed CIS checks per host", ["host"])
host_compliance_percent = Gauge("cis_host_compliance_percent", "Compliance percentage per host", ["host"])

# Interval to refresh metrics (in seconds)
REFRESH_INTERVAL = 60

def load_report():
    """Load the merged CIS JSON report"""
    with open(JSON_REPORT_FILE) as f:
        return json.load(f)

def update_metrics(report):
    """Update Prometheus metrics from the JSON report"""
    cluster = report.get("cluster_summary", {})

    total_checks = cluster.get("total_checks", 0)
    total_passed = cluster.get("total_passed", 0)
    total_failed = cluster.get("total_failed", 0)
    compliance_percent = (total_passed / total_checks * 100) if total_checks > 0 else 0

    cluster_total_checks.set(total_checks)
    cluster_passed_checks.set(total_passed)
    cluster_failed_checks.set(total_failed)
    cluster_compliance_percent.set(compliance_percent)

    for host in cluster.get("hosts", []):
        host_name = host.get("host", "unknown")
        h_total = host.get("total_checks", 0)
        h_passed = host.get("passed", 0)
        h_failed = host.get("failed", 0)
        h_compliance = (h_passed / h_total * 100) if h_total > 0 else 0

        host_total_checks.labels(host=host_name).set(h_total)
        host_passed_checks.labels(host=host_name).set(h_passed)
        host_failed_checks.labels(host=host_name).set(h_failed)
        host_compliance_percent.labels(host=host_name).set(h_compliance)

def main():
    print("Starting CIS Prometheus exporter on port 9000...")
    start_http_server(9000)  # Prometheus will scrape http://<host>:9000/metrics
    while True:
        try:
            report = load_report()
            update_metrics(report)
        except Exception as e:
            print(f"Error reading/updating metrics: {e}")
        time.sleep(REFRESH_INTERVAL)

if __name__ == "__main__":
    main()
