#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
[[ ${COMPOSE_PROJECT_NAME:-} =~ ^dlearnci[0-9]+$ ]] || exit 2
: "${LAB_PORT:?}" "${RELEASE:?}" "${API_IMAGE:?}" "${WEB_IMAGE:?}"
# Use a dedicated ephemeral agent. Do not reuse a project, volume or credential directory.
test ! -e .local
test -s api/package-lock.json
test -s web/package-lock.json
[[ "$LAB_PORT" == 18089 ]] || exit 2
[[ "$RELEASE" =~ ^[0-9a-f]{40}$ ]] || exit 2
[[ "$API_IMAGE" == "${REGISTRY:?}/lab/api:$RELEASE" && "$WEB_IMAGE" == "$REGISTRY/lab/web:$RELEASE" ]] || exit 2
existing=$(docker ps -aq --filter "label=com.docker.compose.project=$COMPOSE_PROJECT_NAME")
volumes=$(docker volume ls -q --filter "label=com.docker.compose.project=$COMPOSE_PROJECT_NAME")
[[ -z "$existing$volumes" ]] || exit 3
bash prepare.sh
trap 'docker compose down --volumes' EXIT
docker compose build --pull
docker compose up -d --no-build --wait --wait-timeout 150
EXPECT_RELEASE="$RELEASE" bash smoke.sh
curl -fsS --max-time 10 -X POST "http://127.0.0.1:$LAB_PORT/api/tickets" | jq -e '.id == "1"'
curl -fsS --max-time 10 "http://127.0.0.1:$LAB_PORT/api/tickets" | jq -e '.tickets == "1"'
dest=$(bash backup.sh)
bash restore-check.sh "$dest"
