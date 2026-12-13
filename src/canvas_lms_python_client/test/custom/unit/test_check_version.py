"""
Tests for scripts/ci/check_version.py, which stops a release whose tag doesn't
match the version declared in pyproject.toml, the generator config and the
generated package.
"""

import importlib.util
import pathlib

import pytest

REPO_ROOT = pathlib.Path(__file__).resolve().parents[5]
SCRIPT = REPO_ROOT / "scripts" / "ci" / "check_version.py"

_spec = importlib.util.spec_from_file_location("check_version", SCRIPT)
check_version = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(check_version)


def make_repo(root, pyproject="0.4.0", config="0.4.0", package="0.4.0"):
    (root / "pyproject.toml").write_text(f'[project]\nname = "x"\nversion = "{pyproject}"\n')
    (root / "openapi-generator-config.yaml").write_text(
        f'generatorName: python\npackageVersion: "{config}"\n'
    )
    pkg = root / "src" / "canvas_lms_python_client"
    pkg.mkdir(parents=True)
    (pkg / "__init__.py").write_text(f'"""doc"""\n\n__version__ = "{package}"\n')
    return root


def test_matching_tag_passes(tmp_path):
    assert check_version.check("v0.4.0", make_repo(tmp_path)) == []


@pytest.mark.parametrize(
    ("kwargs", "where"),
    [
        ({"pyproject": "0.4.1"}, "pyproject.toml"),
        ({"config": "0.4.1"}, "packageVersion"),
        ({"package": "0.4.1"}, "__version__"),
    ],
)
def test_each_mismatch_is_named(tmp_path, kwargs, where):
    problems = check_version.check("v0.4.0", make_repo(tmp_path, **kwargs))
    assert len(problems) == 1
    assert where in problems[0]
    assert "'0.4.1'" in problems[0]
    assert "v0.4.0" in problems[0]


def test_tag_disagreeing_with_all_three(tmp_path):
    assert len(check_version.check("v0.4.1", make_repo(tmp_path))) == 3


@pytest.mark.parametrize("tag", ["0.4.0", "v0.4", "v0.4.0-rc1", "release-0.4.0"])
def test_malformed_tag_is_rejected(tmp_path, tag):
    problems = check_version.check(tag, make_repo(tmp_path))
    assert problems == [f"tag {tag!r} is not of the form vX.Y.Z"]


def test_missing_version_is_reported(tmp_path):
    root = make_repo(tmp_path)
    (root / "openapi-generator-config.yaml").write_text("generatorName: python\n")
    assert check_version.check("v0.4.0", root) == [
        "openapi-generator-config.yaml packageVersion declares no version"
    ]


def test_repository_declares_one_version_everywhere():
    versions = set(check_version.declared_versions().values())
    assert len(versions) == 1, versions


def test_main_exit_codes(tmp_path, monkeypatch, capsys):
    monkeypatch.setattr(check_version, "REPO_ROOT", make_repo(tmp_path))
    monkeypatch.setattr(check_version.check, "__defaults__", (tmp_path,))
    assert check_version.main(["v0.4.0"]) == 0
    assert check_version.main(["v0.5.0"]) == 1
    assert "but the tag is v0.5.0" in capsys.readouterr().err
    assert check_version.main([]) == 2
