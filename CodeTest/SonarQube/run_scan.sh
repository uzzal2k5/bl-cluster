#!/bin/bash

# Replace with your actual token
#Token ID = bldr-dev
SONAR_TOKEN="sqp_b8f7d1e29a3b3b1322f568dc59d34a9ff545b724"

# Run scan.sh inside the SonarQube container
#docker exec -e SONAR_TOKEN=$SONAR_TOKEN -it sonarqube bash -c "/usr/src/project/scan.sh"


docker exec -e SONAR_TOKEN=sqp_b8f7d1e29a3b3b1322f568dc59d34a9ff545b724 -it sonar_scanner bash /usr/src/project/scan.sh
