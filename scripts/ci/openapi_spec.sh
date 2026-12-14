#!/usr/bin/env bash
# Write the OpenAPI spec of a running canvas-lms (scripts/ci/start_canvas.sh)
# to OUTPUT.
#
# Usage: scripts/ci/openapi_spec.sh OUTPUT
#
# Environment:
#   CANVAS_COMPOSE  compose command for the stack
#                   (default: docker compose -f ci/canvas/docker-compose.ci.yml)
#   CANVAS_SERVICE  the running web service (default: web)
set -euo pipefail

out="${1:?usage: openapi_spec.sh OUTPUT}"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
read -r -a compose <<< "${CANVAS_COMPOSE:-docker compose -f $repo_root/ci/canvas/docker-compose.ci.yml}"
service="${CANVAS_SERVICE:-web}"

"${compose[@]}" exec -T "$service" bundle exec rake "doc:openapi[/tmp/canvas.openapi.yaml]" >&2
"${compose[@]}" cp "$service:/tmp/canvas.openapi.yaml" "$out"
"${compose[@]}" exec -T "$service" rm -f /tmp/canvas.openapi.yaml
echo "openapi_spec.sh: wrote $out ($(wc -c < "$out") bytes)" >&2
