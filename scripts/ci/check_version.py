#!/usr/bin/env python3
"""Check that a release tag matches every place the client declares its version.

Usage:
    scripts/ci/check_version.py vX.Y.Z

The version lives in pyproject.toml, in openapi-generator-config.yaml's
packageVersion, and in the generated package's __version__ (which the
generator copies from packageVersion). A release is built only when all three
equal the tag without its leading "v".
"""

from __future__ import annotations

import re
import sys
import tomllib
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
TAG = re.compile(r"^v(\d+\.\d+\.\d+)$")


def declared_versions(root: Path = REPO_ROOT) -> dict[str, str | None]:
    """Each file that declares the version, mapped to what it declares."""
    pyproject = tomllib.loads((root / "pyproject.toml").read_text())
    config = (root / "openapi-generator-config.yaml").read_text()
    package = (root / "src" / "canvas_lms_python_client" / "__init__.py").read_text()

    def first(pattern: str, text: str) -> str | None:
        match = re.search(pattern, text, re.M)
        return match.group(1) if match else None

    return {
        "pyproject.toml": pyproject.get("project", {}).get("version"),
        "openapi-generator-config.yaml packageVersion": first(
            r"""^packageVersion:\s*["']?([^"'\s]+)""", config
        ),
        "src/canvas_lms_python_client/__init__.py __version__": first(
            r"""^__version__\s*=\s*["']([^"']+)""", package
        ),
    }


def check(tag: str, root: Path = REPO_ROOT) -> list[str]:
    """Return one message per problem; empty when the tag matches everywhere."""
    match = TAG.match(tag)
    if not match:
        return [f"tag {tag!r} is not of the form vX.Y.Z"]
    version = match.group(1)
    return [
        f"{where} declares {found!r}, but the tag is {tag}"
        if found
        else f"{where} declares no version"
        for where, found in declared_versions(root).items()
        if found != version
    ]


def main(argv: list[str] | None = None) -> int:
    args = sys.argv[1:] if argv is None else argv
    if len(args) != 1:
        print(__doc__.strip().splitlines()[2].strip(), file=sys.stderr)
        return 2
    problems = check(args[0])
    for problem in problems:
        print(f"check_version: {problem}", file=sys.stderr)
    if not problems:
        print(f"check_version: {args[0]} matches every declared version")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
