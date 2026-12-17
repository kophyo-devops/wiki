#!/usr/bin/env bash
# Read-only rendering/inspection. Output can include sensitive configuration.
set -euo pipefail
umask 077
[[ $# -eq 1 ]] || { echo "Usage: bash inspect-compose.sh <instance-directory>"; exit 2; }
cd "$1"
mapfile -t candidates < <(find config -maxdepth 1 -type f \( -name compose.yml -o -name compose.yaml -o -name docker-compose.yml -o -name docker-compose.yaml \))
[[ ${#candidates[@]} -eq 1 ]] || { echo "Review generated files; expected exactly one root Compose manifest"; exit 2; }
manifest="${candidates[0]}"
docker compose -f "$manifest" config --quiet
echo "Services:"
docker compose -f "$manifest" config --services
echo "Images (tags are not necessarily immutable):"
docker compose -f "$manifest" config --images
mkdir -p evidence
docker compose -f "$manifest" config > evidence/rendered-compose.yml
chmod 600 evidence/rendered-compose.yml
echo "Review evidence/rendered-compose.yml locally: ports, mounts, privileged, host network, restart, credentials and data locations."
