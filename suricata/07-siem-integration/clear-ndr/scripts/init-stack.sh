#!/usr/bin/env bash
# Render only. Never starts a service. Run on the Linux host using its own Docker daemon.
set -euo pipefail
umask 077
if [[ $# -ne 2 ]]; then
  echo "Usage: bash init-stack.sh <trusted-profile.env> <new-instance-directory>" >&2
  exit 2
fi
profile=$(realpath "$1")
instance=$(realpath -m "$2")
[[ -f "$profile" ]] || { echo "Profile missing"; exit 2; }
# Source only a locally reviewed, trusted shell assignment file.
source "$profile"
for key in TEMPLATE_VERSION CAPTURE_IFACE HOME_NET SEARCH_HEAP WARM_AGE DELETE_AGE RESTART_MODE; do
  [[ -n "${!key:-}" ]] || { echo "Missing $key"; exit 2; }
done
[[ $(uname -m) == x86_64 ]] || { echo "amd64 required"; exit 2; }
[[ "$TEMPLATE_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 2
[[ "$RESTART_MODE" == no || "$RESTART_MODE" == unless-stopped ]] || exit 2
command -v stamusctl >/dev/null
docker info --format '{{.OSType}}' | grep -qx linux
docker compose version
ip link show "$CAPTURE_IFACE" >/dev/null
mkdir -p "$instance"
cd "$instance"
[[ ! -e config ]] || { echo "Existing config: use change-controlled upgrade"; exit 2; }
stamusctl compose init --version "$TEMPLATE_VERSION" \
  "suricata.interfaces=$CAPTURE_IFACE" \
  "suricata.homenet=$HOME_NET" \
  "opensearch.memory=$SEARCH_HEAP" \
  "opensearch.ism.warm_min_index_age=$WARM_AGE" \
  "opensearch.ism.delete_min_index_age=$DELETE_AGE" \
  "globals.restartmode=$RESTART_MODE" \
  "nginx.ssl.enabled=true" \
  "opensearch.openport=false" \
  "opensearch.dashboards.openport=false" \
  "rabbitmq.openport=false" \
  "arkime.openport=false" \
  "cron.updatesurirules.enabled=false" \
  "aichat=false"
echo "Generated configuration. Review actual published ports, credentials, volumes and versions BEFORE starting."
find config -maxdepth 2 -type f \( -name compose.yml -o -name compose.yaml -o -name docker-compose.yml -o -name docker-compose.yaml \) -print
