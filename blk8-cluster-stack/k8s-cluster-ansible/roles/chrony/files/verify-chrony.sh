#!/usr/bin/env bash

set -euo pipefail

LOGFILE="/var/log/chrony-status.log"
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

echo "===== Chrony Status Report: $TIMESTAMP =====" | sudo tee -a "$LOGFILE"

echo -e "\n>>> chronyc sources" | sudo tee -a "$LOGFILE"
chronyc sources 2>&1 | sudo tee -a "$LOGFILE"

echo -e "\n>>> chronyc tracking" | sudo tee -a "$LOGFILE"
chronyc tracking 2>&1 | sudo tee -a "$LOGFILE"

echo -e "\n>>> systemctl status chronyd" | sudo tee -a "$LOGFILE"
sudo systemctl status chronyd --no-pager 2>&1 | sudo tee -a "$LOGFILE"

echo -e "\n===== End of Report =====\n" | sudo tee -a "$LOGFILE"
