#!/usr/bin/env bash
# Run on a Linux lab host or in the Linux home directory inside WSL.
set -euo pipefail
cd "$(dirname "$0")"
umask 077
mkdir -p .local
chmod 700 .local
for secret in db_admin db_app grafana_password; do
  f=".local/$secret"
  if [[ ! -e "$f" ]]; then
    openssl rand -hex 24 > "$f"
  fi
  test -s "$f"
  # Different container UIDs read individual read-only files. Parent stays 0700.
  chmod 0444 "$f"
done
for service in api web; do
  if [[ ! -s "$service/package-lock.json" ]]; then
    echo "Resolving $service dependencies for the first lab build"
    docker run --rm --user "$(id -u):$(id -g)" \
      --mount "type=bind,src=$PWD/$service,dst=/src" -w /src \
      -e HOME=/tmp node:24-bookworm-slim \
      npm install --package-lock-only --ignore-scripts --no-audit --no-fund
    test -s "$service/package-lock.json"
  fi
done
docker compose config --quiet
echo "Ready to build."
