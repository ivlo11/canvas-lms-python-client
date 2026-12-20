"""
Tests for scripts/ci/release_notes.py, which writes a GitHub Release's notes
from generation.lock.yaml.
"""

import importlib.util
import pathlib
import sys

REPO_ROOT = pathlib.Path(__file__).resolve().parents[5]
SCRIPT = REPO_ROOT / "scripts" / "ci" / "release_notes.py"

_spec = importlib.util.spec_from_file_location("release_notes", SCRIPT)
release_notes = importlib.util.module_from_spec(_spec)
sys.modules[_spec.name] = release_notes
_spec.loader.exec_module(release_notes)

SHA = "bf3d7d8ff3e4879e1b702999287838fdf1a2db44"
DIGEST = "sha256:" + "a" * 64
LOCK = f"""canvas_lms:
  repository: https://github.com/ivlo11/canvas-lms.git
  ref: {SHA}
generator:
  image: openapitools/openapi-generator-cli
  version: 7.29.0-SNAPSHOT
  digest: {DIGEST}
"""


def test_notes_name_every_lock_input(tmp_path, capsys):
    lock = tmp_path / "generation.lock.yaml"
    lock.write_text(LOCK)
    assert release_notes.main(["v0.1.0", "--lock", str(lock), "--offline"]) == 0
    notes = capsys.readouterr().out
    for expected in (
        "https://github.com/ivlo11/canvas-lms.git",
        f"| canvas-lms ref | `{SHA}` |",
        f"| canvas-lms commit | `{SHA}` |",
        "openapitools/openapi-generator-cli` 7.29.0-SNAPSHOT",
        DIGEST,
        "canvas-lms-python-client@v0.1.0",
    ):
        assert expected in notes


def test_bad_lock_fails(tmp_path, capsys):
    lock = tmp_path / "generation.lock.yaml"
    lock.write_text(LOCK.replace("version: 7.29.0-SNAPSHOT", "version: latest"))
    assert release_notes.main(["v0.1.0", "--lock", str(lock), "--offline"]) == 1
    assert "floating tag" in capsys.readouterr().err
