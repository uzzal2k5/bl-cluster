#!/bin/bash
set -euo pipefail

# Read Keycloak database password from Podman/Docker secret
KEYCLOAK_PASSWORD_FILE="/run/secrets/kc_db_password"
if [[ ! -f "$KEYCLOAK_PASSWORD_FILE" ]]; then
    echo "ERROR: Secret file $KEYCLOAK_PASSWORD_FILE not found"
    exit 1
fi

KEYCLOAK_PASSWORD=$(<"$KEYCLOAK_PASSWORD_FILE")

# Create role and database if not exists
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" <<-EOSQL
    -- Create role if it doesn't exist
    DO
    \$\$
    BEGIN
        IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'keycloak') THEN
            CREATE ROLE keycloak WITH LOGIN PASSWORD '${KEYCLOAK_PASSWORD}';
        END IF;
    END
    \$\$;

    -- Create database if it doesn't exist, else alter owner
    DO
    \$\$
    BEGIN
        IF NOT EXISTS (SELECT FROM pg_database WHERE datname = 'keycloak') THEN
            CREATE DATABASE keycloak OWNER keycloak;
        ELSE
            ALTER DATABASE keycloak OWNER TO keycloak;
        END IF;
    END
    \$\$;

    -- Grant privileges (optional but safe)
    GRANT ALL PRIVILEGES ON DATABASE keycloak TO keycloak;
EOSQL
