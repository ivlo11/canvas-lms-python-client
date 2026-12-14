#!/usr/bin/env bash
# Regenerate the client in place from SPEC and fail if the committed
# generated code differs. Run it on a clean checkout: it rewrites src/.
#
# Usage: scripts/ci/check_drift.sh SPEC [DIFF_FILE]
#
#   SPEC       canvas.openapi.yaml (from scripts/ci/openapi_spec.sh)
#   DIFF_FILE  where to write the full diff on drift (default: drift.diff)
#
# Exits 0 when regeneration changes nothing under src/, 1 on drift (the
# changed paths are listed on stderr), 2 if src/ was already dirty.
set -euo pipefail

spec="${1:?usage: check_drift.sh SPEC [DIFF_FILE]}"
diff_file="${2:-drift.diff}"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$repo_root"

if [[ -n "$(git status --porcelain -- src)" ]]; then
  echo "check_drift.sh: src/ has uncommitted changes; run it on a clean checkout" >&2
  git status --short -- src >&2
  exit 2
fi

# The generator logs thousands of lines; keep them out of the way unless
# regeneration itself fails
log="$(mktemp)"
trap 'rm -f "$log"' EXIT
if ! scripts/ci/regenerate.sh "$spec" src > "$log" 2>&1; then
  tail -n 50 "$log" >&2
  echo "check_drift.sh: regeneration failed" >&2
  exit 1
fi

changes="$(git status --porcelain -- src)"
if [[ -z "$changes" ]]; then
  echo "check_drift.sh: generated code matches the committed code" >&2
  exit 0
fi

# Show new files in the diff as well as changed ones
git add --intent-to-add -- src
git diff -- src > "$diff_file"
echo "check_drift.sh: regeneration changed $(wc -l <<< "$changes" | tr -d ' ') paths (full diff in $diff_file):" >&2
echo "$changes" >&2
if [[ -n "${GITHUB_ACTIONS:-}" ]]; then
  echo "::error title=Generated code drift::Regenerating from the pinned inputs changed $(wc -l <<< "$changes" | tr -d ' ') files under src/. Regenerate with scripts/ci/regenerate.sh and commit, or revert the template change."
fi
exit 1
