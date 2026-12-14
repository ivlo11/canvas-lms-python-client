#!/usr/bin/env bash
# Build the canvas-lms images that ci/canvas/docker-compose.ci.yml runs.
#
# Usage: scripts/ci/build_canvas.sh CANVAS_LMS_DIR
#
#   CANVAS_LMS_DIR  a checkout of the canvas-lms repository, normally at the
#                   commit generation.lock.yaml resolves to
#
# Environment:
#   CANVAS_IMAGE           web image tag (default: canvas-lms-ci:local)
#   CANVAS_POSTGRES_IMAGE  Postgres image tag (default: canvas-lms-ci-postgres:local)
#
# The web image is built in two steps: the fork's own Dockerfile (system
# packages, Ruby, Node), then ci/canvas/Dockerfile on top (source, configs,
# gems). Postgres comes from the fork's docker-compose/postgres, which adds
# the extensions canvas-lms needs.
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: $0 CANVAS_LMS_DIR" >&2
  exit 2
fi

src="$(cd "$1" && pwd)"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
web_image="${CANVAS_IMAGE:-canvas-lms-ci:local}"
postgres_image="${CANVAS_POSTGRES_IMAGE:-canvas-lms-ci-postgres:local}"
base_image="${web_image%:*}-base:${web_image##*:}"

docker build -t "$base_image" "$src"
docker build -t "$web_image" --build-arg "BASE=$base_image" \
  -f "$repo_root/ci/canvas/Dockerfile" "$src"
docker build -t "$postgres_image" "$src/docker-compose/postgres"

echo "built $web_image and $postgres_image from $src" >&2
