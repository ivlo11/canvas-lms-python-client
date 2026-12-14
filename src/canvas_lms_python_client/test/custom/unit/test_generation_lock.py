"""
Tests for scripts/ci/read_lock.py, which checks generation.lock.yaml and
resolves its canvas-lms ref. git is stubbed, so these run offline.
"""

import importlib.util
import pathlib
import subprocess

import pytest

REPO_ROOT = pathlib.Path(__file__).resolve().parents[5]
SCRIPT = REPO_ROOT / "scripts" / "ci" / "read_lock.py"

_spec = importlib.util.spec_from_file_location("read_lock", SCRIPT)
read_lock = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(read_lock)

REPO = "https://github.com/ivlo11/canvas-lms.git"
SHA = "b4c31b0df7b5852dd82dea8ea32a35796216a839"
TAG_SHA = "1c9f0bb80130000000000000000000000000beef"
DIGEST = "sha256:" + "a" * 64


def lock_text(ref=SHA, version="v7.28.0", digest=DIGEST, drop=None):
    lines = {
        "repository": f"  repository: {REPO}",
        "ref": f"  ref: {ref}",
        "image": "  image: openapitools/openapi-generator-cli",
        "version": f"  version: {version}",
        "digest": f"  digest: {digest}",
    }
    if drop:
        del lines[drop]
    return "\n".join(
        [
            "# comment",
            "canvas_lms:",
            *(v for k, v in lines.items() if k in ("repository", "ref")),
            "",
            "generator:",
            *(v for k, v in lines.items() if k in ("image", "version", "digest")),
            "",
        ]
    )


@pytest.fixture
def write_lock(tmp_path):
    def write(**kwargs):
        path = tmp_path / "generation.lock.yaml"
        path.write_text(lock_text(**kwargs))
        return path

    return write


class FakeGit:
    """Answers ls-remote from a ref table and fetch from a set of commits."""

    def __init__(self, refs=None, commits=()):
        self.refs = refs or {}
        self.commits = set(commits)
        self.calls = []

    def __call__(self, *args):
        self.calls.append(args)
        if args[0] == "ls-remote":
            wanted = args[2:]
            out = "".join(f"{self.refs[r]}\t{r}\n" for r in wanted if r in self.refs)
            return subprocess.CompletedProcess(args, 0, out, "")
        if args[0] == "init":
            return subprocess.CompletedProcess(args, 0, "", "")
        if "fetch" in args:
            return subprocess.CompletedProcess(args, 0 if args[-1] in self.commits else 128, "", "")
        raise AssertionError(f"unexpected git call {args}")


@pytest.fixture
def fake_git(monkeypatch):
    def install(**kwargs):
        git = FakeGit(**kwargs)
        monkeypatch.setattr(read_lock, "run_git", git)
        return git

    return install


def test_sha_ref_resolves_to_itself(write_lock, fake_git):
    fake_git(commits={SHA})
    values = read_lock.read_lock(write_lock())
    assert values["CANVAS_LMS_REF"] == SHA
    assert values["CANVAS_LMS_COMMIT"] == SHA
    assert values["CANVAS_LMS_REPOSITORY"] == REPO
    assert values["GENERATOR_IMAGE_REF"] == f"openapitools/openapi-generator-cli@{DIGEST}"


def test_unknown_sha_fails(write_lock, fake_git):
    fake_git(commits=set())
    with pytest.raises(read_lock.LockError, match="is not a commit"):
        read_lock.read_lock(write_lock())


def test_annotated_tag_resolves_to_peeled_commit(write_lock, fake_git):
    fake_git(
        refs={
            "refs/tags/release/2026-05-20.1": "f" * 40,
            "refs/tags/release/2026-05-20.1^{}": TAG_SHA,
        }
    )
    values = read_lock.read_lock(write_lock(ref="release/2026-05-20.1"))
    assert values["CANVAS_LMS_REF"] == "release/2026-05-20.1"
    assert values["CANVAS_LMS_COMMIT"] == TAG_SHA


def test_lightweight_tag_resolves(write_lock, fake_git):
    fake_git(refs={"refs/tags/v1": TAG_SHA})
    assert read_lock.read_lock(write_lock(ref="v1"))["CANVAS_LMS_COMMIT"] == TAG_SHA


def test_branch_name_is_rejected(write_lock, fake_git):
    fake_git(refs={"refs/heads/master": SHA})
    with pytest.raises(read_lock.LockError, match="'master' is a branch"):
        read_lock.read_lock(write_lock(ref="master"))


def test_unknown_tag_is_rejected(write_lock, fake_git):
    fake_git()
    with pytest.raises(read_lock.LockError, match="is not a tag or commit"):
        read_lock.read_lock(write_lock(ref="nope"))


def test_abbreviated_sha_is_rejected_without_network(write_lock, fake_git):
    git = fake_git()
    with pytest.raises(read_lock.LockError, match="abbreviated SHA"):
        read_lock.read_lock(write_lock(ref=SHA[:11]))
    assert git.calls == []


@pytest.mark.parametrize("field", ["repository", "ref", "image", "version", "digest"])
def test_missing_field_is_named(write_lock, fake_git, field):
    fake_git()
    with pytest.raises(read_lock.LockError, match=rf"\.{field}"):
        read_lock.read_lock(write_lock(drop=field))


@pytest.mark.parametrize("version", ["latest", "latest-release", "7.27", "snapshot"])
def test_floating_generator_version_is_rejected(write_lock, fake_git, version):
    fake_git()
    with pytest.raises(read_lock.LockError, match="floating tag"):
        read_lock.read_lock(write_lock(version=version))


@pytest.mark.parametrize("version", ["v7.28.0", "7.29.0-SNAPSHOT"])
def test_release_or_digest_pinned_snapshot_is_accepted(write_lock, fake_git, version):
    fake_git()
    assert read_lock.read_lock(write_lock(version=version), offline=True)["GENERATOR_VERSION"] == version


def test_bad_digest_is_rejected(write_lock, fake_git):
    fake_git()
    with pytest.raises(read_lock.LockError, match="digest"):
        read_lock.read_lock(write_lock(digest="sha256:abc"))


def test_canary_branch_overrides_ref(write_lock, fake_git):
    tip = "c" * 40
    fake_git(refs={"refs/heads/master": tip})
    values = read_lock.read_lock(write_lock(), branch="master")
    assert values["CANVAS_LMS_COMMIT"] == tip
    assert values["CANVAS_LMS_REF"] == tip


def test_offline_checks_shape_only(write_lock, fake_git):
    git = fake_git()
    values = read_lock.read_lock(write_lock(), offline=True)
    assert values["CANVAS_LMS_COMMIT"] == SHA
    assert git.calls == []


def test_main_prints_key_values_and_exit_codes(write_lock, fake_git, capsys):
    fake_git(commits={SHA})
    assert read_lock.main(["--lock", str(write_lock())]) == 0
    out = capsys.readouterr().out.splitlines()
    assert f"CANVAS_LMS_COMMIT={SHA}" in out
    assert read_lock.main(["--lock", str(write_lock(ref="master"))]) == 1
    assert "must be a full 40-character commit SHA" in capsys.readouterr().err


def test_committed_lock_file_is_well_formed():
    values = read_lock.read_lock(REPO_ROOT / "generation.lock.yaml", offline=True)
    assert len(values["CANVAS_LMS_COMMIT"]) == 40
