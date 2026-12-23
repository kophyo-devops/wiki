#!/usr/bin/env bash
set -euo pipefail
set +x
cd "$(dirname "$0")"
: "${REGISTRY:?}" "${REG_USER:?}" "${REG_PASS:?}" "${RELEASE:?}" "${API_IMAGE:?}" "${WEB_IMAGE:?}"
[[ "$RELEASE" =~ ^[0-9a-f]{40}$ ]]
[[ "$API_IMAGE" == "$REGISTRY/lab/api:$RELEASE" && "$WEB_IMAGE" == "$REGISTRY/lab/web:$RELEASE" ]]
export DOCKER_CONFIG
DOCKER_CONFIG=$(mktemp -d)
trap 'rm -rf -- "$DOCKER_CONFIG"' EXIT
printf '%s' "$REG_PASS" | docker login "$REGISTRY" --username "$REG_USER" --password-stdin
unset REG_PASS
for ref in "$API_IMAGE" "$WEB_IMAGE"; do
  docker push "$ref"
done
pinned() {
  local line
  line=$(docker image inspect --format '{{range .RepoDigests}}{{println .}}{{end}}' "$1" |
    awk -v prefix="${1%:*}@sha256:" 'index($0, prefix)==1 {print}')
  [[ "$line" == "${1%:*}@sha256:"* && "${line#*@}" =~ ^sha256:[0-9a-f]{64}$ ]] || return 1
  printf '%s' "$line"
}
api=$(pinned "$API_IMAGE")
web=$(pinned "$WEB_IMAGE")
printf 'RELEASE=%s\nAPI_IMAGE=%s\nWEB_IMAGE=%s\n' "$RELEASE" "$api" "$web" > release.env
