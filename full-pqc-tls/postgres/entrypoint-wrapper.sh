#!/bin/bash
# Copy certs with correct ownership for PostgreSQL
# Full PQC variant uses separate ECDSA certs for PostgreSQL (pg-ca.crt, pg-server.*)
if [ -d /certs ]; then
    cp /certs/pg-server.crt /var/lib/postgresql/server.crt
    cp /certs/pg-server.key /var/lib/postgresql/server.key
    cp /certs/pg-ca.crt /var/lib/postgresql/ca.crt
    chmod 600 /var/lib/postgresql/server.key
    chown postgres:postgres /var/lib/postgresql/server.crt /var/lib/postgresql/server.key /var/lib/postgresql/ca.crt
fi

# Delegate to the official PostgreSQL entrypoint
exec docker-entrypoint.sh "$@"
