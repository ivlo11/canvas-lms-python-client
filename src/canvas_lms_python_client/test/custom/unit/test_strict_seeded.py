"""
Tests for --strict-seeded: missing seeded data fails a test under the option and
skips it without, with the same reason. Missing credentials skip either way.
"""

import pathlib

import pytest

pytest_plugins = ["pytester"]

SRC = pathlib.Path(__file__).resolve().parents[4]
REASON = "no account calendar visible to the admin found in the seeded Canvas instance"


@pytest.fixture
def run(pytester, monkeypatch):
    """Run a missing-data test and a missing-credentials test in a fresh pytest."""
    monkeypatch.setenv("PYTHONPATH", str(SRC))
    monkeypatch.setenv("CANVAS_BASE_URL", "http://localhost:1")
    monkeypatch.delenv("CANVAS_ADMIN_API_TOKEN", raising=False)
    pytester.makeini("[pytest]\nasyncio_mode = auto\n")
    pytester.makeconftest("from canvas_lms_python_client.test.custom.conftest import *\n")
    pytester.makepyfile(
        """
        from canvas_lms_python_client.test.custom.integration.seeded_data import require

        def test_data_present():
            assert require([1], "number") == [1]

        def test_data_missing():
            require([], "account calendar visible to the admin")

        def test_seed_option_named():
            require([], "module progress", "--module-progress")

        async def test_credentials_missing(canvas_admin_api_client):
            raise AssertionError("ran without credentials")
        """
    )
    # A separate process: the option sets a module global this run shares
    return lambda *args: pytester.runpytest_subprocess("-rsf", *args)


def test_missing_data_skips_without_the_option(run):
    result = run()

    result.assert_outcomes(passed=1, skipped=3)
    result.stdout.fnmatch_lines([f"SKIPPED*: {REASON}"])
    result.stdout.fnmatch_lines(["SKIPPED*no module progress*(run the seed script with --module-progress)"])


def test_missing_data_fails_under_strict_seeded(run):
    result = run("--strict-seeded")

    result.assert_outcomes(passed=1, failed=2, skipped=1)
    result.stdout.fnmatch_lines(["*_ test_data_missing _*", REASON])
    result.stdout.fnmatch_lines(["SKIPPED*CANVAS_ADMIN_API_TOKEN*"])
