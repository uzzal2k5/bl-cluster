#!/bin/bash
set -euo pipefail

# Read Keycloak database password from Podman/Docker secret
GITEA_PASSWORD_FILE="/run/secrets/gitea_db_password"
if [[ ! -f "$GITEA_PASSWORD_FILE" ]]; then
    echo "ERROR: Secret file $GITEA_PASSWORD_FILE not found"
    exit 1
fi

GITEA_PASSWORD=$(<"$GITEA_PASSWORD_FILE")

# Create role and database if not exists
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" <<-EOSQL
    -- Create role if it doesn't exist
    DO
    \$\$
    BEGIN
        IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'gitea') THEN
            CREATE ROLE gitea WITH LOGIN PASSWORD '${GITEA_PASSWORD}';
        END IF;
    END
    \$\$;

    -- Create database if it doesn't exist, else alter owner
    DO
    \$\$
    BEGIN
        IF NOT EXISTS (SELECT FROM pg_database WHERE datname = 'gitea') THEN
            CREATE DATABASE gitea OWNER gitea;
        ELSE
            ALTER DATABASE gitea OWNER TO gitea;
        END IF;
    END
    \$\$;

    -- Grant privileges (optional but safe)
    GRANT ALL PRIVILEGES ON DATABASE gitea TO gitea;
EOSQL
