#!/bin/bash
# generate-user-ssl-cert.sh
# -------------------------------------------------------------------------
# Purpose  : Generate a private key and self-signed certificate for a user
# Author   : MD SHAFIQUL ISLAM (Uzzal)
# Email    : uzzal2k5@gmail.com
# Mobile   : +880-1715519132
# Company: Banglalink
# Signature: 1a2b3c4d-5678-90ef-gh12-ijkl34567890
# Version  : 1.1
# Created: 2025-09-02
# -------------------------------------------------------------------------
# Usage: ./generate-user-ssl-cert.sh -u shafiq -o ./certs -d 730
set -euo pipefail

# Default values
OUTPUT_DIR="."
DAYS_VALID=365

# Usage message
usage() {
    echo "Usage: $0 -u <username> [-o <output-dir>] [-d <days-valid>]"
    echo "  -u <username>   : Name of the user"
    echo "  -o <output-dir> : Directory to save .key and .crt files (default: current directory)"
    echo "  -d <days-valid> : Number of days the certificate is valid (default: 365)"
    exit 1
}

# Parse arguments
while getopts "u:o:d:h" opt; do
    case $opt in
        u) USERNAME="$OPTARG" ;;
        o) OUTPUT_DIR="$OPTARG" ;;
        d) DAYS_VALID="$OPTARG" ;;
        h) usage ;;
        *) usage ;;
    esac
done

# Validate username
if [[ -z "${USERNAME:-}" ]]; then
    echo "Error: username is required"
    usage
fi

# Ensure output directory exists
mkdir -p "$OUTPUT_DIR"

KEY_FILE="$OUTPUT_DIR/$USERNAME.key"
CRT_FILE="$OUTPUT_DIR/$USERNAME.crt"

# Generate private key
openssl genrsa -out "$KEY_FILE" 2048

# Generate self-signed certificate
openssl req -new -x509 -key "$KEY_FILE" -out "$CRT_FILE" -days "$DAYS_VALID" -subj "/CN=$USERNAME"

echo "Generated:"
echo "  Private Key : $KEY_FILE"
echo "  Certificate : $CRT_FILE"
