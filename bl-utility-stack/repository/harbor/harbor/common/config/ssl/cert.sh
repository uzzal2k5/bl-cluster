# Generate private key
openssl genrsa -out harbor.key 4096

# Generate CSR (replace with your Harbor hostname)
openssl req -new -key harbor.key -out harbor.csr \
  -subj "/C=BD/ST=Dhaka/L=Dhaka/O=Banglalink/OU=IT/CN=harbor.shafiq.local"

# Generate self-signed certificate valid for 10 years
openssl x509 -req -days 3650 -in harbor.csr -signkey harbor.key -out harbor.crt
