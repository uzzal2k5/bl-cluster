#!/usr/bin/env bash
# scan.sh - Run SonarQube scan for Ansible project

# Fail if any command fails
set -euo pipefail

# Check if SONAR_TOKEN is set
if [[ -z "${SONAR_TOKEN:-}" ]]; then
  echo "❌ Error: SONAR_TOKEN is not set. Please export it or pass it with -e."
  exit 1
fi

# Example SonarQube scan command (replace with your project details)
sonar-scanner \
  -Dsonar.projectKey=bl-cluster \
  -Dsonar.sources=/usr/src/project \
  -Dsonar.host.url=http://sonarqube:9000 \
  -Dsonar.login="$SONAR_TOKEN"
