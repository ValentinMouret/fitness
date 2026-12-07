#!/usr/bin/env bash
set -euo pipefail
cd /srv/fitness
exec 9>.release.lock
flock -n 9 || { echo 'Another release is running' >&2; exit 1; }
sha=${1:?Usage: release.sh <git-sha>}
[[ $sha =~ ^[0-9a-f]{40}$ ]] || { echo 'Expected a full Git SHA' >&2; exit 1; }
image="fitness:$sha"
test -s .env || { echo 'Missing /srv/fitness/.env' >&2; exit 1; }
docker image inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "$image" |
  grep -Fxq "GIT_SHA=$sha" || { echo 'Image GIT_SHA does not match' >&2; exit 1; }

export APP_IMAGE=$(docker image inspect --format '{{.Id}}' "$image")
[[ $APP_IMAGE =~ ^sha256:[0-9a-f]{64}$ ]] || exit 1
compose() { ./compose.sh "$@"; }
compose up -d --wait postgres
./backup.sh "release/$sha"
compose run --rm --no-deps maintenance run db:migrate
compose run --rm --no-deps maintenance /app/deploy/provision-runtime.ts
if grep -q '^MCP_DATABASE_URL=.' .env; then
  compose run --rm --no-deps maintenance scripts/provision-mcp-reader.ts
fi
compose up -d --wait --wait-timeout 180 --remove-orphans app cloudflared
curl -fsS http://127.0.0.1:5174/healthz | grep -Fq "\"sha\":\"$sha\""

# Verify React Router action CSRF check allows our public HTTPS origin behind cloudflared
# and still rejects foreign origins.
action_ok=$(curl -sS -o /dev/null -w '%{http_code}' -X POST \
  -H 'Host: fitness.valentinmouret.io' \
  -H 'Origin: https://fitness.valentinmouret.io' \
  http://127.0.0.1:5174/__release_origin_probe.data)
action_bad=$(curl -sS -o /dev/null -w '%{http_code}' -X POST \
  -H 'Host: fitness.valentinmouret.io' \
  -H 'Origin: https://evil.example' \
  http://127.0.0.1:5174/__release_origin_probe.data)
[[ "$action_ok" != "400" && "$action_bad" == "400" ]] || {
  echo "Action-origin CSRF probe failed: same-origin=$action_ok foreign=$action_bad" >&2
  exit 1
}

echo "APP_IMAGE=$APP_IMAGE" > release.env

# shellcheck disable=SC2016 # cron expands the date, not this shell.
(crontab -l 2>/dev/null | grep -v backup.sh || true
  echo '17 3 * * * /srv/fitness/backup.sh "daily/$(date -u +\%F)"') | crontab -
docker image prune -af --filter "until=168h" >/dev/null
echo "Released source $sha, image $APP_IMAGE"
