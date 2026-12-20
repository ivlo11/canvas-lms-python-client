#!/usr/bin/env bash
# Regenerate the client from an OpenAPI spec with the generator pinned in
# generation.lock.yaml.
#
# Usage: scripts/ci/regenerate.sh SPEC [OUTPUT_SRC]
#   SPEC        path to canvas.openapi.yaml (from `rake doc:openapi`)
#   OUTPUT_SRC  directory to generate into (default: src). It must already
#               hold a copy of src/ so the generator's ignore file and the
#               custom files are respected.
#
# The generator lists a test stub in .openapi-generator/FILES only in the run
# that creates it. Stubs that already exist are kept in the manifest, so a
# regeneration from an unchanged spec leaves FILES unchanged.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
spec="${1:?usage: regenerate.sh SPEC [OUTPUT_SRC]}"
out="${2:-$repo_root/src}"

[[ -f "$spec" ]] || { echo "regenerate.sh: spec not found: $spec" >&2; exit 1; }
[[ -f "$out/.openapi-generator-ignore" ]] || {
  echo "regenerate.sh: $out has no .openapi-generator-ignore; pass a copy of src/" >&2
  exit 1
}

image_ref="$(python3 "$repo_root/scripts/ci/read_lock.py" --offline \
  | sed -n 's/^GENERATOR_IMAGE_REF=//p')"

spec_dir="$(cd "$(dirname "$spec")" && pwd)"
spec_name="$(basename "$spec")"
out="$(cd "$out" && pwd)"
manifest="$out/.openapi-generator/FILES"
old_manifest="$(mktemp)"
trap 'rm -f "$old_manifest"' EXIT
[[ -f "$manifest" ]] && cp "$manifest" "$old_manifest"

docker pull --quiet "$image_ref" >/dev/null
docker run --rm \
  --user "$(id -u):$(id -g)" \
  -v "$repo_root:/local:ro" \
  -v "$spec_dir:/spec:ro" \
  -v "$out:/out" \
  "$image_ref" generate \
  -i "/spec/$spec_name" \
  -c /local/openapi-generator-config.yaml \
  -t /local/mustache-templates \
  -o /out

# Keep existing test stubs the generator left out of this run's manifest.
{
  cat "$manifest"
  grep -E '^canvas_lms_python_client/test/test_[^/]+\.py$' "$old_manifest" \
    | while read -r path; do [[ -f "$out/$path" ]] && echo "$path"; done
} | LC_ALL=C sort -u > "$manifest.new"
mv "$manifest.new" "$manifest"

# A by-product of every run, gitignored in the repo.
rm -f "$out/canvas_lms_python_client_README.md"
