#!/usr/bin/env python3
"""Print a release's notes: the inputs it was generated from and how to install it.

Usage:
    scripts/ci/release_notes.py TAG [--lock PATH] [--offline]

Reads generation.lock.yaml through read_lock.py, so the canvas-lms ref is
resolved to the commit it points at (or taken as is with --offline, which
only works for a SHA ref).
"""

from __future__ import annotations

import argparse
import importlib.util
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
REPOSITORY = "ivlo11/canvas-lms-python-client"


def _read_lock_module():
    spec = importlib.util.spec_from_file_location("read_lock", REPO_ROOT / "scripts" / "ci" / "read_lock.py")
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def render(tag: str, inputs: dict[str, str]) -> str:
    """Markdown notes for TAG from read_lock.py's KEY=value inputs."""
    return "\n".join(
        [
            f"Generated from these inputs (`generation.lock.yaml` at `{tag}`):",
            "",
            "| input | value |",
            "|---|---|",
            f"| canvas-lms repository | {inputs['CANVAS_LMS_REPOSITORY']} |",
            f"| canvas-lms ref | `{inputs['CANVAS_LMS_REF']}` |",
            f"| canvas-lms commit | `{inputs['CANVAS_LMS_COMMIT']}` |",
            f"| generator | `{inputs['GENERATOR_IMAGE']}` {inputs['GENERATOR_VERSION']} |",
            f"| generator digest | `{inputs['GENERATOR_DIGEST']}` |",
            "",
            "Attached: the wheel, the sdist and the `canvas.openapi.yaml` the client was generated from.",
            "",
            "Install:",
            "",
            "```bash",
            f'pdm add "git+https://github.com/{REPOSITORY}@{tag}"',
            "```",
            "",
        ]
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("tag")
    parser.add_argument("--lock", type=Path)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args(argv)
    read_lock = _read_lock_module()
    try:
        inputs = read_lock.read_lock(args.lock or read_lock.DEFAULT_LOCK, offline=args.offline)
    except read_lock.LockError as exc:
        print(f"release_notes.py: {exc}", file=sys.stderr)
        return 1
    print(render(args.tag, inputs), end="")
    return 0


if __name__ == "__main__":
    sys.exit(main())
