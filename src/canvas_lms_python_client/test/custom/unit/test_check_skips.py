"""
Tests for scripts/ci/check_skips.py, which fails an integration run on any
skipped test that ci/expected-skips.txt doesn't list with a reason.
"""

import importlib.util
import pathlib
import sys

import pytest

REPO_ROOT = pathlib.Path(__file__).resolve().parents[5]
SCRIPT = REPO_ROOT / "scripts" / "ci" / "check_skips.py"

_spec = importlib.util.spec_from_file_location("check_skips", SCRIPT)
check_skips = importlib.util.module_from_spec(_spec)
# dataclasses looks the module up in sys.modules while the class is built
sys.modules[_spec.name] = check_skips
_spec.loader.exec_module(check_skips)

MODULE = "src.canvas_lms_python_client.test.custom.integration"


def junit(*cases):
    """A pytest JUnit report; each case is (module, name, skip message or None)."""
    body = []
    for module, name, skip in cases:
        inner = "" if skip is None else f'<skipped type="pytest.skip" message="{skip}">x</skipped>'
        body.append(f'<testcase classname="{MODULE}.{module}" name="{name}" time="0.1">{inner}</testcase>')
    return f'<testsuites><testsuite name="pytest">{"".join(body)}</testsuite></testsuites>'


SKIPPED = junit(
    ("test_observees", "test_observees_pagination", "observer needs 2 observees"),
    ("test_paginated_models", "test_rubrics_typed", None),
)


def test_listed_skip_passes():
    result = check_skips.check(SKIPPED, "test_observees::test_observees_pagination | one observee seeded\n")
    assert result.ok
    assert result.listed == [
        ("test_observees::test_observees_pagination", "one observee seeded", "observer needs 2 observees")
    ]


def test_unlisted_skip_fails():
    result = check_skips.check(SKIPPED, "# nothing expected\n")
    assert not result.ok
    assert result.unlisted == [("test_observees::test_observees_pagination", "observer needs 2 observees")]


@pytest.mark.parametrize(
    "line",
    [
        "test_observees::test_observees_pagination",
        "test_observees::test_observees_pagination |",
        "test_observees::test_observees_pagination |   ",
    ],
)
def test_listed_entry_without_reason_fails(line):
    result = check_skips.check(SKIPPED, line + "\n")
    assert not result.ok
    assert "has no reason" in result.errors[0]


def test_duplicate_entry_fails():
    text = "test_observees::test_observees_pagination | a\ntest_observees::test_observees_pagination | b\n"
    assert "listed twice" in check_skips.check(SKIPPED, text).errors[0]


def test_listed_test_that_ran_is_reported_but_passes():
    text = "test_observees::test_observees_pagination | a\ntest_paginated_models::test_rubrics_typed | b\n"
    result = check_skips.check(SKIPPED, text)
    assert result.ok
    assert result.stale == ["test_paginated_models::test_rubrics_typed"]


def test_parametrized_and_class_ids():
    assert check_skips.test_id(f"{MODULE}.test_get_contract", "test_every_get_parses[admin]") == (
        "test_get_contract::test_every_get_parses[admin]"
    )
    assert check_skips.test_id(f"{MODULE}.test_things.TestGroup", "test_one") == "test_things::TestGroup::test_one"


def test_main_writes_job_summary(tmp_path, monkeypatch):
    report = tmp_path / "junit.xml"
    report.write_text(SKIPPED)
    expected = tmp_path / "expected.txt"
    expected.write_text("test_observees::test_observees_pagination | one observee seeded\n")
    summary = tmp_path / "summary.md"
    monkeypatch.setenv("GITHUB_STEP_SUMMARY", str(summary))
    assert check_skips.main(["check_skips.py", str(report), str(expected)]) == 0
    assert "| `test_observees::test_observees_pagination` | one observee seeded |" in summary.read_text()


def test_main_fails_on_unlisted_skip_and_missing_report(tmp_path):
    report = tmp_path / "junit.xml"
    report.write_text(SKIPPED)
    empty = tmp_path / "expected.txt"
    empty.write_text("")
    assert check_skips.main(["check_skips.py", str(report), str(empty)]) == 1
    assert check_skips.main(["check_skips.py", str(tmp_path / "missing.xml"), str(empty)]) == 1
    assert check_skips.main(["check_skips.py"]) == 2
