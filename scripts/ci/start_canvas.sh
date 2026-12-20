#!/usr/bin/env bash
# Start a fresh canvas-lms from ci/canvas/docker-compose.ci.yml and wait
# until its health check passes.
#
# Usage: scripts/ci/start_canvas.sh
#
# Environment:
#   CANVAS_COMPOSE  compose command for the stack
#                   (default: docker compose -f ci/canvas/docker-compose.ci.yml)
#
# The database is set up in a one-off container before the web service
# starts. A web app that boots before the tables exist caches a dummy
# database shard, and from then on rejects every API token with a 401.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
read -r -a compose <<< "${CANVAS_COMPOSE:-docker compose -f $repo_root/ci/canvas/docker-compose.ci.yml}"

"${compose[@]}" up -d --wait postgres redis
"${compose[@]}" run --rm --no-deps web bundle exec rake db:create db:initial_setup
"${compose[@]}" up -d --wait web
