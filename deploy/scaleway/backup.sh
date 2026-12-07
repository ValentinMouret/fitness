#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
target="${1:?Usage: backup.sh <daily/date-or-release/sha>}"

HC_PING_URL=""
if [ -r ./healthchecks.env ]; then
  # shellcheck disable=SC1091
  . ./healthchecks.env
fi

ping_hc() {
  local suffix="${1:-}"
  if [ -n "$HC_PING_URL" ] && [[ "$target" == daily/* ]]; then
    curl -6 -fsS -m 10 --retry 3 -o /dev/null "${HC_PING_URL}${suffix}" || true
  fi
}

ping_hc "/start"
if python3 ./backup.py backup "$target"; then
  ping_hc ""
else
  rc=$?
  ping_hc "/fail"
  exit "$rc"
fi
