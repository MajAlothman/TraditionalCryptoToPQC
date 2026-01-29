#!/bin/bash
set -euo pipefail

CERTS_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$CERTS_DIR"

echo "Generating Full PQC TLS certificates..."
echo "  Nginx: ML-DSA-65 (post-quantum signing) + ML-KEM key exchange (configured in Nginx)"
echo "  PostgreSQL: ECDSA P-256 (traditional, for internal compatibility)"

# --- Nginx certificates (ML-DSA-65, generated via OQS-enabled OpenSSL) ---
docker run --rm --user root -v "$CERTS_DIR:/certs" -w /certs openquantumsafe/curl:latest sh -c '
    # CA key and certificate (ML-DSA-65)
    openssl req -x509 -new -newkey mldsa65 -keyout ca.key -out ca.crt \
        -nodes -days 365 -subj "/CN=FullPQC-TLS-CA/O=PQC-Demo"

    # Nginx server key and certificate (ML-DSA-65)
    openssl req -new -newkey mldsa65 -keyout nginx-server.key -out nginx-server.csr \
        -nodes -subj "/CN=nginx/O=PQC-Demo"
    openssl x509 -req -in nginx-server.csr -CA ca.crt -CAkey ca.key \
        -CAcreateserial -out nginx-server.crt -days 365

    rm -f nginx-server.csr ca.srl
    chmod 644 nginx-server.key ca.key
'

# --- PostgreSQL certificates (ECDSA P-256, standard OpenSSL) ---
# PostgreSQL uses traditional certs for internal Flask->PG connection compatibility
openssl ecparam -genkey -name prime256v1 -out pg-ca.key
openssl req -x509 -new -key pg-ca.key -out pg-ca.crt -days 365 \
    -subj "/CN=FullPQC-TLS-PG-CA/O=PQC-Demo"

openssl ecparam -genkey -name prime256v1 -out pg-server.key
openssl req -new -key pg-server.key -out pg-server.csr \
    -subj "/CN=postgres/O=PQC-Demo"
openssl x509 -req -in pg-server.csr -CA pg-ca.crt -CAkey pg-ca.key \
    -CAcreateserial -out pg-server.crt -days 365

chmod 600 pg-server.key

# Clean up
rm -f *.csr *.srl

echo "Certificates generated in $CERTS_DIR"
echo "  Nginx certs: ca.crt, nginx-server.crt, nginx-server.key (ML-DSA-65)"
echo "  PG certs:    pg-ca.crt, pg-server.crt, pg-server.key (ECDSA P-256)"
