#!/usr/bin/env python3
"""Read generation.lock.yaml, check it, and print its inputs as KEY=value.

Usage:
    scripts/ci/read_lock.py [--lock PATH] [--offline] [--branch NAME]

The canvas-lms ref must be a full commit SHA or a tag that exists in the
repository. A branch name or an abbreviated SHA is rejected, so a build never
follows a moving target. --branch NAME is for the canary only: it ignores the
lock file's ref and resolves the tip of NAME instead.

--offline checks the file's shape without contacting the repository; the
printed CANVAS_LMS_COMMIT is then the ref itself for a SHA, and empty for a tag.

Uses only the standard library so it can run before any dependency is
installed.
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
import tempfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_LOCK = REPO_ROOT / "generation.lock.yaml"

REQUIRED = {
    "canvas_lms": ("repository", "ref"),
    "generator": ("image", "version", "digest"),
}

FULL_SHA = re.compile(r"^[0-9a-f]{40}$")
HEX = re.compile(r"^[0-9a-f]{4,39}$")
DIGEST = re.compile(r"^sha256:[0-9a-f]{64}$")
# The image is pulled by digest, so the version only names what the digest
# is. A floating tag (latest, latest-release) would name nothing in
# particular; a -SNAPSHOT build is allowed because the digest fixes it.
GENERATOR_VERSION = re.compile(r"^v?\d+\.\d+\.\d+(-SNAPSHOT)?$")


class LockError(Exception):
    """The lock file is malformed or names something that can't be used."""


def parse_lock(text: str) -> dict[str, dict[str, str]]:
    """
    Parse the lock file's two-level mapping of plain scalars.

    The file is ours and deliberately simple, so anything outside that shape
    is an error rather than something to guess at.
    """
    data: dict[str, dict[str, str]] = {}
    section: dict[str, str] | None = None
    for number, raw in enumerate(text.splitlines(), start=1):
        line = raw.split(" #", 1)[0].rstrip()
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        indented = line.startswith("  ")
        key, sep, value = line.strip().partition(":")
        if not sep or not key:
            raise LockError(f"line {number}: expected 'key: value', got {raw.strip()!r}")
        value = value.strip().strip("'\"")
        if not indented:
            if value:
                raise LockError(f"line {number}: top-level key {key!r} must be a section")
            section = data.setdefault(key, {})
        else:
            if section is None:
                raise LockError(f"line {number}: {key!r} is not inside a section")
            if not value:
                raise LockError(f"line {number}: {key!r} has no value")
            section[key] = value
    return data


def check_shape(data: dict[str, dict[str, str]]) -> None:
    """Fail on a missing field, a bad digest or a floating generator tag."""
    missing = [
        f"{section}.{field}"
        for section, fields in REQUIRED.items()
        for field in fields
        if not data.get(section, {}).get(field)
    ]
    if missing:
        raise LockError(f"missing field(s): {', '.join(missing)}")
    generator = data["generator"]
    if not DIGEST.match(generator["digest"]):
        raise LockError(
            f"generator.digest {generator['digest']!r} must be 'sha256:' and 64 hex characters"
        )
    if not GENERATOR_VERSION.match(generator["version"]):
        raise LockError(
            f"generator.version {generator['version']!r} must name a version "
            "(vX.Y.Z, or X.Y.Z-SNAPSHOT for a build pinned by digest), not a floating tag"
        )


def run_git(*args: str) -> subprocess.CompletedProcess[str]:
    """Run git; split out so tests can stub it."""
    return subprocess.run(["git", *args], capture_output=True, text=True, check=False)


def ls_remote(repository: str, *refs: str) -> dict[str, str]:
    """Map each listed ref name to its SHA."""
    result = run_git("ls-remote", repository, *refs)
    if result.returncode != 0:
        raise LockError(f"cannot reach {repository}: {result.stderr.strip()}")
    found = {}
    for line in result.stdout.splitlines():
        sha, _, name = line.partition("\t")
        found[name] = sha
    return found


def commit_exists(repository: str, sha: str) -> bool:
    """Fetch only the commit object (no trees or blobs) to prove it exists."""
    with tempfile.TemporaryDirectory() as tmp:
        if run_git("init", "-q", "--bare", tmp).returncode != 0:
            raise LockError("git init failed")
        fetched = run_git(
            "-C", tmp, "fetch", "-q", "--depth=1", "--filter=tree:0", repository, sha
        )
        return fetched.returncode == 0


def ref_error(ref: str, why: str) -> LockError:
    return LockError(
        f"canvas_lms.ref {ref!r} {why}; it must be a full 40-character commit SHA "
        "or an existing tag"
    )


def resolve_ref(repository: str, ref: str, offline: bool = False) -> str:
    """Return the commit SHA the lock file's ref names, or raise LockError."""
    if FULL_SHA.match(ref):
        if not offline and not commit_exists(repository, ref):
            raise ref_error(ref, f"is not a commit in {repository}")
        return ref
    if HEX.match(ref):
        raise ref_error(ref, "is an abbreviated SHA")
    if offline:
        return ""
    tag = f"refs/tags/{ref}"
    branch = f"refs/heads/{ref}"
    found = ls_remote(repository, tag, f"{tag}^{{}}", branch)
    # An annotated tag's peeled entry (^{}) is the commit; a lightweight tag
    # has only the plain entry.
    sha = found.get(f"{tag}^{{}}") or found.get(tag)
    if sha:
        return sha
    if branch in found:
        raise ref_error(ref, "is a branch")
    raise ref_error(ref, f"is not a tag or commit in {repository}")


def resolve_branch(repository: str, branch: str) -> str:
    """Return the tip SHA of a branch (canary only)."""
    name = f"refs/heads/{branch}"
    sha = ls_remote(repository, name).get(name)
    if not sha:
        raise LockError(f"branch {branch!r} not found in {repository}")
    return sha


def read_lock(
    path: Path = DEFAULT_LOCK, offline: bool = False, branch: str | None = None
) -> dict[str, str]:
    """Return the lock file's inputs as environment-style variables."""
    try:
        text = path.read_text()
    except OSError as exc:
        raise LockError(f"cannot read {path}: {exc.strerror}") from exc
    data = parse_lock(text)
    check_shape(data)
    canvas, generator = data["canvas_lms"], data["generator"]
    repository, ref = canvas["repository"], canvas["ref"]
    if branch:
        commit = resolve_branch(repository, branch)
        ref = commit
    else:
        commit = resolve_ref(repository, ref, offline=offline)
    return {
        "CANVAS_LMS_REPOSITORY": repository,
        "CANVAS_LMS_REF": ref,
        "CANVAS_LMS_COMMIT": commit,
        "GENERATOR_IMAGE": generator["image"],
        "GENERATOR_VERSION": generator["version"],
        "GENERATOR_DIGEST": generator["digest"],
        "GENERATOR_IMAGE_REF": f"{generator['image']}@{generator['digest']}",
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--lock", type=Path, default=DEFAULT_LOCK)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--branch", help="canary only: resolve this branch's tip")
    args = parser.parse_args(argv)
    try:
        values = read_lock(args.lock, offline=args.offline, branch=args.branch)
    except LockError as exc:
        print(f"generation.lock.yaml: {exc}", file=sys.stderr)
        return 1
    for key, value in values.items():
        print(f"{key}={value}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
