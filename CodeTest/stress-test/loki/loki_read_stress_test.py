#!/usr/bin/env python3
import subprocess
import sys
import importlib
import time
import concurrent.futures
import csv
from datetime import datetime

# -----------------------------
# Ensure required package is installed
# -----------------------------
def install_and_import(package):
    try:
        return importlib.import_module(package)
    except ImportError:
        print(f"[INFO] Package '{package}' not found. Installing...")
        subprocess.check_call([sys.executable, "-m", "pip", "install", "--user", package])
        return importlib.import_module(package)

requests = install_and_import("requests")

# -----------------------------
# Configuration
# -----------------------------
LOKI_URL = "https://cmk8sloki.banglalink.net:3100/loki/api/v1/query_range"  # Use query_range for large time spans
QUERY = '{job="stress-test"} |= "error"'
CONCURRENT_QUERIES = 200
ITERATIONS = 500
OUTPUT_CSV = "loki_stress_report.csv"
RETRY_COUNT = 3
RETRY_DELAY = 2
TIME_RANGE_DAYS = 30
TIME_RANGE_SECONDS = TIME_RANGE_DAYS * 24 * 60 * 60
CA_CERT_PATH = "./certs/ca.crt"  # Set to None to ignore TLS verification
LIMIT = 1000  # Max log entries per query request

# -----------------------------
# Function to execute a single query
# -----------------------------
def execute_query(query_id):
    iteration_results = []
    for i in range(ITERATIONS):
        start_time = time.time()
        # Calculate Loki start and end time in nanoseconds
        end_ns = int(time.time() * 1e9)
        start_ns = int((time.time() - TIME_RANGE_SECONDS) * 1e9)
        for attempt in range(1, RETRY_COUNT + 1):
            try:
                r = requests.get(
                    LOKI_URL,
                    params={
                        "query": QUERY,
                        "start": start_ns,
                        "end": end_ns,
                        "limit": LIMIT
                    },
                    timeout=60,
                    verify=CA_CERT_PATH if CA_CERT_PATH else False
                )
                latency = time.time() - start_time
                status = "success" if r.status_code == 200 else "failure"
                iteration_results.append({
                    "query_id": query_id,
                    "iteration": i+1,
                    "status_code": r.status_code,
                    "status": status,
                    "latency_s": round(latency, 3),
                    "timestamp": datetime.now().isoformat()
                })
                break
            except Exception as e:
                latency = time.time() - start_time
                iteration_results.append({
                    "query_id": query_id,
                    "iteration": i+1,
                    "status_code": None,
                    "status": "error",
                    "latency_s": round(latency, 3),
                    "error": str(e),
                    "timestamp": datetime.now().isoformat()
                })
                if attempt < RETRY_COUNT:
                    time.sleep(RETRY_DELAY)
    return iteration_results

# -----------------------------
# Execute stress test concurrently
# -----------------------------
def run_stress_test():
    all_results = []
    print(f"[INFO] Starting Loki read stress test with {CONCURRENT_QUERIES} parallel queries...")
    with concurrent.futures.ThreadPoolExecutor(max_workers=CONCURRENT_QUERIES) as executor:
        futures = [executor.submit(execute_query, qid) for qid in range(CONCURRENT_QUERIES)]
        for future in concurrent.futures.as_completed(futures):
            all_results.extend(future.result())
    print("[INFO] Stress test completed.")
    return all_results

# -----------------------------
# Generate CSV report
# -----------------------------
def generate_report(results):
    if not results:
        print("[WARNING] No results to write to CSV.")
        return
    keys = results[0].keys()
    with open(OUTPUT_CSV, "w", newline="") as csvfile:
        writer = csv.DictWriter(csvfile, fieldnames=keys)
        writer.writeheader()
        writer.writerows(results)
    print(f"[INFO] Test report generated: {OUTPUT_CSV}")

# -----------------------------
# Main execution
# -----------------------------
if __name__ == "__main__":
    results = run_stress_test()
    generate_report(results)
