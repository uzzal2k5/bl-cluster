#!/bin/bash
set -e

# Loop over plugins in plugins.txt and install them one by one
while read plugin; do
  echo "Installing plugin: $plugin"
  jenkins-plugin-cli --plugins $plugin
done < /usr/share/jenkins/ref/plugins.txt

echo "All plugins installed."
