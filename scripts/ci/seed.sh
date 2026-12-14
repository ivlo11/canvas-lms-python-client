#!/usr/bin/env bash
# Seed a running canvas-lms container with scripts/seed/canvas_seed.rb --all
# and hand the role tokens to the caller.
#
# Usage: scripts/ci/seed.sh
#
# Environment:
#   CANVAS_COMPOSE   compose command for the canvas-lms stack
#                    (default: docker compose -f ci/canvas/docker-compose.ci.yml)
#   CANVAS_SERVICE   the running web service (default: web)
#   CANVAS_BASE_URL  the URL the tests reach canvas-lms at (default: http://localhost:3000)
#   GITHUB_ENV       set by GitHub Actions: the variables are appended there,
#                    and each token is masked first so it never shows in the log
#
# Outside Actions it prints `export NAME="value"` lines on stdout, so
#   eval "$(scripts/ci/seed.sh)"
# sets the variables in the current shell. The seed script's own output goes
# to stderr.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
read -r -a compose <<< "${CANVAS_COMPOSE:-docker compose -f $repo_root/ci/canvas/docker-compose.ci.yml}"
service="${CANVAS_SERVICE:-web}"
base_url="${CANVAS_BASE_URL:-http://localhost:3000}"

env_file="$(mktemp)"
trap 'rm -f "$env_file"' EXIT

"${compose[@]}" cp "$repo_root/scripts/seed/canvas_seed.rb" "$service:/tmp/canvas_seed.rb"
"${compose[@]}" exec -T "$service" bundle exec rails runner /tmp/canvas_seed.rb \
  --all --env-file /tmp/canvas_seed.env --base-url "$base_url" >&2
"${compose[@]}" cp "$service:/tmp/canvas_seed.env" "$env_file"
"${compose[@]}" exec -T "$service" rm -f /tmp/canvas_seed.env

while IFS='=' read -r name value; do
  [[ -n "$name" ]] || continue
  if [[ -n "${GITHUB_ENV:-}" ]]; then
    # Mask before the value is written anywhere a later step could print it
    [[ "$name" == *_TOKEN ]] && echo "::add-mask::$value"
    echo "$name=$value" >> "$GITHUB_ENV"
  else
    printf 'export %s=%q\n' "$name" "$value"
  fi
done < "$env_file"

[[ -n "${GITHUB_ENV:-}" ]] && echo "seed.sh: added $(grep -c . "$env_file") variables to GITHUB_ENV" >&2
exit 0
