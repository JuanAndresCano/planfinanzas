#!/bin/bash
# Crea una base de datos y un usuario dedicados para Keycloak, dentro de la misma
# instancia de PostgreSQL que usa la aplicación (ver ADR-0003 y ADR-0006).
#
# Este script solo corre la PRIMERA vez que se inicializa el volumen de datos.
# Para re-ejecutarlo: docker compose down -v && docker compose up -d
set -euo pipefail

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    CREATE USER ${KEYCLOAK_DB_USER} WITH PASSWORD '${KEYCLOAK_DB_PASSWORD}';
    CREATE DATABASE ${KEYCLOAK_DB} OWNER ${KEYCLOAK_DB_USER};
    GRANT ALL PRIVILEGES ON DATABASE ${KEYCLOAK_DB} TO ${KEYCLOAK_DB_USER};
EOSQL

echo "Base de datos '${KEYCLOAK_DB}' creada para Keycloak."
