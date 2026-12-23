#!/usr/bin/env bash
# Restore only a trusted lab archive into a fresh container with no network.
set -euo pipefail
cd "$(dirname "$0")"
dest=${1:?Pass the directory printed by backup.sh}
(cd "$dest" && sha256sum -c SHA256SUMS)
image=$(docker inspect --format '{{.Image}}' "$(docker compose ps -q db)")
start=$SECONDS
id=$(docker run -d --rm --network none --tmpfs /var/lib/postgresql/data:rw,size=256m \
  -e POSTGRES_DB=verify -e POSTGRES_PASSWORD_FILE=/run/secrets/db_admin \
  --mount "type=bind,src=$PWD/.local/db_admin,dst=/run/secrets/db_admin,readonly" "$image")
trap 'docker stop -t 5 "$id" >/dev/null || true' EXIT
for i in {1..60}; do
  if docker exec "$id" pg_isready -q -h 127.0.0.1 -U postgres -d verify; then break; fi
  sleep 1
done
docker exec "$id" pg_isready -h 127.0.0.1 -U postgres -d verify
docker exec -i "$id" pg_restore -U postgres -d verify --no-owner --no-privileges \
  --exit-on-error --single-transaction < "$dest/db.dump"
query='SELECT count(*), coalesce(max(id),0), coalesce(sum(id),0) FROM public.tickets'
actual=$(docker exec "$id" psql -XAt -v ON_ERROR_STOP=1 -U postgres -d verify -c "$query")
[[ "$actual" == "$(cat "$dest/expected.txt")" ]] || { echo "Mismatch: $actual" >&2; exit 1; }
docker exec "$id" psql -XAt -v ON_ERROR_STOP=1 -U postgres -d verify \
  -c 'BEGIN; INSERT INTO public.tickets DEFAULT VALUES RETURNING id; ROLLBACK;'
printf 'Restore OK · count|max|sum = %s · %ss\n' "$actual" "$((SECONDS-start))"
