#!/usr/bin/env bash
# Stop writers for the short comparison window. Never pause the database.
set -euo pipefail
cd "$(dirname "$0")"
umask 077
mkdir -p .local/backups
dest=$(mktemp -d ".local/backups/$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX")
query='SELECT count(*), coalesce(max(id),0), coalesce(sum(id),0) FROM public.tickets'
summary() { docker compose exec -T db psql -XAt -U postgres -d helpdesk -v ON_ERROR_STOP=1 -c "$query"; }
summary > "$dest/before.txt"
docker compose exec -T db pg_dump -U postgres -Fc -d helpdesk > "$dest/db.part"
test -s "$dest/db.part"
docker compose exec -T db pg_restore -l < "$dest/db.part" > "$dest/catalog.txt"
summary > "$dest/expected.txt"
cmp "$dest/before.txt" "$dest/expected.txt"
mv "$dest/db.part" "$dest/db.dump"
(cd "$dest" && sha256sum db.dump expected.txt > SHA256SUMS)
printf '%s\n' "$dest"
