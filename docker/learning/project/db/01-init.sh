#!/bin/sh
# Sourced by the PostgreSQL image on the first initialization only.
psql --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -v ON_ERROR_STOP=1 <<'SQL'
\set app_pass `cat /run/secrets/db_app`
CREATE ROLE desk_app LOGIN PASSWORD :'app_pass';
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
CREATE TABLE public.tickets (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT CONNECT ON DATABASE helpdesk TO desk_app;
GRANT USAGE ON SCHEMA public TO desk_app;
GRANT SELECT, INSERT ON TABLE public.tickets TO desk_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO desk_app;
SQL
