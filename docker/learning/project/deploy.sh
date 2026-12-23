#!/usr/bin/env bash
# Single-host app update. Requires the existing lab database and cache.
set -euo pipefail
cd "$(dirname "$0")"
candidate=${1:?Usage: bash deploy.sh approved.env previous.env}
previous=${2:?Provide a tested previous release}
registry=${REGISTRY:-localhost:15000}
[[ "$registry" =~ ^[a-zA-Z0-9.-]+(:[0-9]+)?$ ]] || exit 2
validate() {
  local -a fields
  mapfile -t fields < "$1" || return 1
  [[ ${#fields[@]} == 3 ]] || return 1
  [[ ${fields[0]} =~ ^RELEASE=[a-f0-9]{40}$ ]] || return 1
  [[ ${fields[1]} == "API_IMAGE=$registry/lab/api@sha256:"* ]] || return 1
  [[ ${fields[2]} == "WEB_IMAGE=$registry/lab/web@sha256:"* ]] || return 1
  [[ ${fields[1]#*@} =~ ^sha256:[a-f0-9]{64}$ && ${fields[2]#*@} =~ ^sha256:[a-f0-9]{64}$ ]] || return 1
}
unset API_IMAGE WEB_IMAGE RELEASE
validate "$previous"
validate "$candidate"
exec 9>.local/deploy.lock
flock -n 9 || exit 3
for manifest in "$previous" "$candidate"; do
  docker compose --env-file "$manifest" config --quiet
  docker compose --env-file "$manifest" pull api web
done
apply_release() {
  local target
  target=$(sed -n 's/^RELEASE=//p' "$1") || return 1
  docker compose --env-file "$1" up -d --no-deps --no-build --pull never \
    --wait --wait-timeout 90 api web || return 1
  # Recreating the API may leave a previous upstream address cached briefly.
  local attempt
  for attempt in 1 2 3; do
    if EXPECT_RELEASE="$target" bash smoke.sh; then break; fi
    if [[ "$attempt" == 3 ]]; then return 1; fi
    sleep 3
  done
  cp "$1" .local/active.tmp && mv .local/active.tmp .local/active.env
}
if apply_release "$candidate"; then
  echo "Release verified"
else
  echo "Candidate failed. Reverting app images." >&2
  apply_release "$previous" || { echo "Rollback failed. Escalate now." >&2; exit 2; }
  echo "Previous release restored" >&2
  exit 1
fi
