#!/bin/bash
# Prepares a Claude Code cloud sandbox to run the pre-commit gate
# (`bun scripts/precommit-gate.ts` → `bun run gate`), the same as CI.
# Runs via the SessionStart hook; does nothing outside remote sessions.
#
# The sandbox has no Docker and runs as root, so the gate skips the stages that
# need them there (see `cloudSkips` in scripts/gate.ts). CI runs every stage.

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

set -uo pipefail
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/..}" || exit 0

log=/tmp/sandbox-setup.log
: >"$log"
failures=()

# Exports for this script and, through CLAUDE_ENV_FILE, for later Bash calls
# (and therefore for git hooks run from them).
persist() {
  export "$1=$2"
  if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
    printf 'export %s=%q\n' "$1" "$2" >>"$CLAUDE_ENV_FILE"
  fi
}
prepend_path() {
  case ":$PATH:" in *":$1:"*) ;; *) persist PATH "$1:$PATH" ;; esac
}
as_root() { if [ "$(id -u)" = 0 ]; then "$@"; else sudo -n "$@"; fi; }
as_postgres() {
  if [ "$(id -u)" = 0 ]; then runuser -u postgres -- "$@"; else sudo -n -u postgres "$@"; fi
}

step() {
  local name=$1
  shift
  echo "▸ $name" >>"$log"
  if "$@" >>"$log" 2>&1; then
    echo "✓ $name"
  else
    echo "✗ $name"
    failures+=("$name")
  fi
}

install_bun() {
  local want
  want=$(cat .bun-version)
  prepend_path "$HOME/.bun/bin"
  [ "$(bun --version 2>/dev/null)" = "$want" ] && return 0
  curl -fsSL https://bun.sh/install | bash -s "bun-v$want" || return 1
  [ "$(bun --version)" = "$want" ]
}

install_node() {
  local want arch dir
  want=$(cat .node-version)
  [ "$(node --version 2>/dev/null)" = "v$want" ] && return 0
  case $(uname -m) in
  x86_64) arch=x64 ;;
  aarch64 | arm64) arch=arm64 ;;
  *) return 1 ;;
  esac
  dir="$HOME/.local/node-v$want"
  if [ ! -x "$dir/bin/node" ]; then
    mkdir -p "$dir" &&
      curl -fsSL "https://nodejs.org/dist/v$want/node-v$want-linux-$arch.tar.xz" |
      tar -xJ -C "$dir" --strip-components=1 || return 1
  fi
  prepend_path "$dir/bin"
  [ "$(node --version)" = "v$want" ]
}

# The gate creates throwaway databases through GATE_POSTGRES_URL; the MCP
# acceptance suite also needs initdb and pg_ctl on PATH.
start_postgres() {
  local bin
  bin=$(ls -d /usr/lib/postgresql/*/bin 2>/dev/null | sort -V | tail -1)
  if [ -z "$bin" ]; then
    as_root apt-get update && as_root apt-get install -y postgresql || return 1
    bin=$(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1)
  fi
  prepend_path "$bin"
  pg_isready -q -h localhost || as_root service postgresql start || return 1
  for _ in $(seq 30); do pg_isready -q -h localhost && break; sleep 1; done
  as_postgres psql -q -c "alter role postgres password 'postgres'" || return 1
  persist GATE_POSTGRES_URL "postgresql://postgres:postgres@localhost:5432/postgres"
}

step "bun $(cat .bun-version)" install_bun
step "node $(cat .node-version)" install_node
# Also runs `prepare`, which installs the husky pre-commit hook.
step "bun install" bun install --frozen-lockfile
step "postgresql" start_postgres
step "playwright browsers" bunx playwright install --with-deps chromium webkit

if [ ${#failures[@]} -eq 0 ]; then
  echo "Sandbox ready for the pre-commit gate (log: $log)."
else
  echo "Sandbox setup incomplete: ${failures[*]}. The pre-commit gate will fail until fixed."
  echo "Last lines of $log:"
  tail -n 30 "$log"
  echo "Network failures need this environment's network access set to allow the download hosts."
fi
exit 0
