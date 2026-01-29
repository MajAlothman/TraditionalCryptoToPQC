#!/bin/bash
set -euo pipefail

CERTS_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$CERTS_DIR"

echo "Generating Traditional TLS certificates (ECDSA P-256)..."

# Generate CA key and certificate
openssl ecparam -genkey -name prime256v1 -out ca.key
openssl req -x509 -new -key ca.key -out ca.crt -days 365 \
    -subj "/CN=TraditionalTLS-CA/O=PQC-Demo"

# Generate Nginx server key and certificate
openssl ecparam -genkey -name prime256v1 -out nginx-server.key
openssl req -new -key nginx-server.key -out nginx-server.csr \
    -subj "/CN=nginx/O=PQC-Demo"
openssl x509 -req -in nginx-server.csr -CA ca.crt -CAkey ca.key \
    -CAcreateserial -out nginx-server.crt -days 365

# Generate PostgreSQL server key and certificate
openssl ecparam -genkey -name prime256v1 -out pg-server.key
openssl req -new -key pg-server.key -out pg-server.csr \
    -subj "/CN=postgres/O=PQC-Demo"
openssl x509 -req -in pg-server.csr -CA ca.crt -CAkey ca.key \
    -CAcreateserial -out pg-server.crt -days 365

# PostgreSQL requires restrictive permissions on the private key
chmod 600 pg-server.key

# Clean up CSR files
rm -f *.csr *.srl

echo "Certificates generated in $CERTS_DIR"
