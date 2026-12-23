#!/usr/bin/env bash
set -euo pipefail

SERVICES=(auth program applicant application document review notification)

for service in "${SERVICES[@]}"; do
  password_var="${service^^}_DB_PASSWORD"
  password="${!password_var:?Missing env var ${password_var}}"

  psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "${POSTGRES_DB:-postgres}" \
    -v db="${service}_db" -v usr="${service}_user" -v pwd="$password" <<'SQL'
SELECT format('CREATE ROLE %I LOGIN PASSWORD %L', :'usr', :'pwd')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'usr') \gexec

SELECT format('CREATE DATABASE %I OWNER %I', :'db', :'usr')
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = :'db') \gexec

REVOKE ALL ON DATABASE :"db" FROM PUBLIC;
SQL
done
