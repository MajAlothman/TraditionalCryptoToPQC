#!/bin/bash
set -euo pipefail

CERTS_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$CERTS_DIR"

echo "Generating ML-KEM TLS certificates (ECDSA P-256 for signing)..."
echo "Key exchange will use X25519MLKEM768 (configured in Nginx, not in certs)"

# Signing stays traditional ECDSA — only key exchange changes to ML-KEM
# Certificate generation is identical to traditional-tls

# Generate CA key and certificate
openssl ecparam -genkey -name prime256v1 -out ca.key
openssl req -x509 -new -key ca.key -out ca.crt -days 365 \
    -subj "/CN=MLKEM-TLS-CA/O=PQC-Demo"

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

chmod 600 pg-server.key

# Clean up CSR files
rm -f *.csr *.srl

echo "Certificates generated in $CERTS_DIR"
