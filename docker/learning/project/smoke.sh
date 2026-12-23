#!/usr/bin/env bash
set -euo pipefail
port=${LAB_PORT:-18080}
base="http://127.0.0.1:$port"
check() { curl -fsS --connect-timeout 3 --max-time 10 "$base$1"; }
check / | grep -F 'HELPDESK' >/dev/null
check /ready | jq -e '.ready == true' >/dev/null
check /api/tickets | jq -e '
  (.tickets | tonumber) >= 0 and (.instance | length > 0) and
  (.views | type == "number") and
  (env.EXPECT_RELEASE == null or .release == env.EXPECT_RELEASE)'
[[ $(curl -sS --max-time 5 -o /dev/null -w '%{http_code}' "$base/metrics") == 404 ]]
echo "OK · web, readiness, tickets, metrics isolation"
