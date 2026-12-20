#!/usr/bin/env bash
# Make the canvas-lms images for the lock file's commit available locally:
# use them if already present, else pull them from the registry, else build
# them (and push if asked).
#
# Usage: scripts/ci/canvas_image.sh
#
# Environment:
#   CANVAS_LMS_REPOSITORY  canvas-lms git URL  } as printed by
#   CANVAS_LMS_COMMIT      full commit SHA     } scripts/ci/read_lock.py
#   CANVAS_IMAGE_REPO      registry repository for the web image
#                          (default: ghcr.io/<owner>/canvas-lms-ci, owner from
#                          GITHUB_REPOSITORY_OWNER, else ivlo11); Postgres goes
#                          to the same name with a -postgres suffix
#   CANVAS_IMAGE_PUSH      "true" to push images built on a miss
#   GITHUB_ENV, GITHUB_OUTPUT, GITHUB_STEP_SUMMARY  set by GitHub Actions
#
# The tag is the canvas-lms commit plus a hash of this repo's build recipe,
# so changing ci/canvas/Dockerfile or build_canvas.sh builds a new image
# instead of reusing one built the old way.
#
# Prints CANVAS_IMAGE=... and CANVAS_POSTGRES_IMAGE=... (the variables
# ci/canvas/docker-compose.ci.yml reads) and appends them to GITHUB_ENV.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
: "${CANVAS_LMS_REPOSITORY:?set CANVAS_LMS_REPOSITORY (see scripts/ci/read_lock.py)}"
: "${CANVAS_LMS_COMMIT:?set CANVAS_LMS_COMMIT (see scripts/ci/read_lock.py)}"

owner="$(tr '[:upper:]' '[:lower:]' <<< "${GITHUB_REPOSITORY_OWNER:-ivlo11}")"
image_repo="${CANVAS_IMAGE_REPO:-ghcr.io/$owner/canvas-lms-ci}"
hash_cmd=(sha256sum)
command -v sha256sum >/dev/null || hash_cmd=(shasum -a 256)
recipe="$(cat "$repo_root/ci/canvas/Dockerfile" "$repo_root/scripts/ci/build_canvas.sh" \
  | "${hash_cmd[@]}" | cut -c1-12)"
tag="$CANVAS_LMS_COMMIT-$recipe"
web_image="$image_repo:$tag"
postgres_image="$image_repo-postgres:$tag"

if docker image inspect "$web_image" "$postgres_image" >/dev/null 2>&1; then
  source=local
elif docker pull --quiet "$web_image" >&2 && docker pull --quiet "$postgres_image" >&2; then
  source=pulled
else
  source=built
  src="$(mktemp -d)"
  trap 'rm -rf "$src"' EXIT
  git -C "$src" init -q
  git -C "$src" fetch -q --depth 1 "$CANVAS_LMS_REPOSITORY" "$CANVAS_LMS_COMMIT"
  git -C "$src" checkout -q FETCH_HEAD
  CANVAS_IMAGE="$web_image" CANVAS_POSTGRES_IMAGE="$postgres_image" \
    "$repo_root/scripts/ci/build_canvas.sh" "$src" >&2
  if [[ "${CANVAS_IMAGE_PUSH:-}" == "true" ]]; then
    docker push --quiet "$web_image" >&2
    docker push --quiet "$postgres_image" >&2
    source="built and pushed"
  fi
fi

echo "canvas_image.sh: $web_image ($source)" >&2
for line in "CANVAS_IMAGE=$web_image" "CANVAS_POSTGRES_IMAGE=$postgres_image"; do
  echo "$line"
  [[ -n "${GITHUB_ENV:-}" ]] && echo "$line" >> "$GITHUB_ENV"
done
[[ -n "${GITHUB_OUTPUT:-}" ]] && echo "source=$source" >> "$GITHUB_OUTPUT"
[[ -n "${GITHUB_STEP_SUMMARY:-}" ]] && echo "canvas-lms image \`$web_image\`: $source" >> "$GITHUB_STEP_SUMMARY"
exit 0
