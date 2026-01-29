# Traditional Crypto to Post-Quantum Cryptography (PQC)

Comparing traditional TLS with post-quantum cryptographic algorithms across four containerized microservice deployments.

## Variants

| Variant | Signing Algorithm | Key Exchange | Host Port |
|---|---|---|---|
| **Traditional TLS** | ECDSA P-256 | ECDHE (X25519) | `8443` |
| **ML-KEM TLS** | ECDSA P-256 | X25519MLKEM768 (hybrid PQC) | `8444` |
| **ML-DSA TLS** | ML-DSA-65 (PQC) | ECDHE (X25519) | `8445` |
| **Full PQC TLS** | ML-DSA-65 (PQC) | X25519MLKEM768 (hybrid PQC) | `8446` |

## Architecture

Each variant runs three Docker containers:

```
Client ──HTTPS/TLS──▶ Nginx ──internal──▶ Flask ──TLS──▶ PostgreSQL
         (port)      (static site +       (API)         (demo DB)
                      reverse proxy)
```

- **Nginx** serves a static page showing the variant's algorithm details and proxies `/api/` requests to the Flask backend
- **Flask** provides JSON API endpoints (`/`, `/health`, `/tls-info`) and connects to PostgreSQL over TLS
- **PostgreSQL** is seeded with demo data and requires TLS for all remote connections

## Prerequisites

- Docker and Docker Compose
- OpenSSL (for traditional cert generation)
- Internet access (to pull `openquantumsafe/nginx` and `openquantumsafe/oqs-ossl3` images for PQC variants)

## Quick Start

```bash
# 1. Generate certificates
cd traditional-tls && bash certs/generate-certs.sh && cd ..
cd mlkem-tls && bash certs/generate-certs.sh && cd ..
cd mldsa-tls && bash certs/generate-certs.sh && cd ..
cd full-pqc-tls && bash certs/generate-certs.sh && cd ..

# 2. Build and run any variant
cd traditional-tls
docker compose up --build -d

# 3. Access the site
# Traditional: https://localhost:8443
# ML-KEM:     https://localhost:8444
# ML-DSA:     https://localhost:8445
# Full PQC:   https://localhost:8446
```

## Verification

### Traditional TLS

```bash
# Check TLS handshake details
openssl s_client -connect localhost:8443 -tls1_3 -brief

# Test API
curl -k https://localhost:8443/api/
curl -k https://localhost:8443/api/health
curl -k https://localhost:8443/api/tls-info
```

### PQC Variants

Standard browsers and `curl` may not support PQC algorithms. Use the OQS-enabled curl image:

```bash
docker run --rm --network host openquantumsafe/curl \
    curl -k https://localhost:8444/api/health

# Check TLS handshake with PQC algorithms
docker run --rm --network host openquantumsafe/curl \
    openssl s_client -connect localhost:8444 -tls1_3 -groups X25519MLKEM768 -brief
```

## PQC Implementation Notes

- PQC support is provided by the [Open Quantum Safe (OQS)](https://openquantumsafe.org/) project's OpenSSL 3 provider
- PQC variants use `openquantumsafe/nginx` as the Nginx base image (OQS-enabled OpenSSL built in)
- ML-DSA certificates are generated using `openquantumsafe/oqs-ossl3` Docker image
- Key exchange uses `X25519MLKEM768` (hybrid), combining classical X25519 with ML-KEM for defense-in-depth
- PostgreSQL uses traditional ECDSA certificates in all variants for internal connection compatibility
- The Flask-to-PostgreSQL connection uses standard TLS; PQC is demonstrated on the external Client-to-Nginx connection
