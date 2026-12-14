#!/usr/bin/env python3
"""Fail an integration run on any skipped test the expected-skips file doesn't list.

Usage:
    scripts/ci/check_skips.py JUNIT_XML [EXPECTED_SKIPS]

JUNIT_XML is pytest's --junitxml report. EXPECTED_SKIPS defaults to
ci/expected-skips.txt, which holds one entry per line:

    test_module::test_name[param] | why the seeded instance can't exercise it

Blank lines and lines starting with # are ignored. Every entry needs a
reason. A test id is the test's module, any class and the test name, as the
job summary prints them.

Exit codes: 0 when every skip is listed, 1 when a skip isn't listed or the
file is malformed, 2 on bad usage. Listed tests that ran instead of skipping
are reported but don't fail the run. With GITHUB_STEP_SUMMARY set, the result
is also written to the job summary.
"""

from __future__ import annotations

import os
import sys
import xml.etree.ElementTree as ET
from dataclasses import dataclass, field
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_EXPECTED = REPO_ROOT / "ci" / "expected-skips.txt"


@dataclass
class Result:
    listed: list[tuple[str, str, str]] = field(default_factory=list)  # id, listed reason, message
    unlisted: list[tuple[str, str]] = field(default_factory=list)  # id, message
    stale: list[str] = field(default_factory=list)
    errors: list[str] = field(default_factory=list)

    @property
    def ok(self) -> bool:
        return not self.unlisted and not self.errors


def parse_expected(text: str) -> tuple[dict[str, str], list[str]]:
    """Expected skips (test id → reason) and any problems with the file."""
    entries: dict[str, str] = {}
    errors: list[str] = []
    for number, raw in enumerate(text.splitlines(), start=1):
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        test_id, sep, reason = (part.strip() for part in line.partition("|"))
        if not sep or not reason:
            errors.append(f"line {number}: {test_id or line!r} has no reason (use 'test id | reason')")
        elif not test_id:
            errors.append(f"line {number}: missing test id before '|'")
        elif test_id in entries:
            errors.append(f"line {number}: {test_id} is listed twice")
        else:
            entries[test_id] = reason
    return entries, errors


def test_id(classname: str, name: str) -> str:
    """Module, any class and test name, e.g. test_observees::test_pagination."""
    parts = classname.split(".")
    starts = [i for i, part in enumerate(parts) if part.startswith("test_")]
    return "::".join(parts[starts[-1] if starts else len(parts) - 1 :] + [name])


def skipped_tests(junit_xml: str) -> dict[str, str]:
    """Skipped test id → pytest's skip message."""
    skipped: dict[str, str] = {}
    for case in ET.fromstring(junit_xml).iter("testcase"):
        skip = case.find("skipped")
        if skip is not None:
            message = skip.get("message") or (skip.text or "").strip()
            skipped[test_id(case.get("classname", ""), case.get("name", ""))] = message
    return skipped


def check(junit_xml: str, expected_text: str) -> Result:
    expected, errors = parse_expected(expected_text)
    result = Result(errors=errors)
    skipped = skipped_tests(junit_xml)
    for test, message in sorted(skipped.items()):
        if test in expected:
            result.listed.append((test, expected[test], message))
        else:
            result.unlisted.append((test, message))
    result.stale = sorted(set(expected) - set(skipped))
    return result


def summary(result: Result) -> str:
    lines = ["## Integration skips", ""]
    if result.errors:
        lines += ["**Expected-skips file has problems:**", ""]
        lines += [f"- {error}" for error in result.errors] + [""]
    if result.unlisted:
        lines += ["**Skipped but not listed in `ci/expected-skips.txt` (fails the run):**", ""]
        lines += [f"- `{test}`: {message}" for test, message in result.unlisted] + [""]
    if result.listed:
        lines += ["| expected skip | listed reason |", "|---|---|"]
        lines += [f"| `{test}` | {reason} |" for test, reason, _ in result.listed] + [""]
    if result.stale:
        lines += ["Listed but not skipped this run (remove them once they keep passing):", ""]
        lines += [f"- `{test}`" for test in result.stale] + [""]
    if not (result.errors or result.unlisted or result.listed or result.stale):
        lines += ["No tests were skipped.", ""]
    return "\n".join(lines)


def main(argv: list[str]) -> int:
    if len(argv) not in (2, 3):
        print("usage: check_skips.py JUNIT_XML [EXPECTED_SKIPS]", file=sys.stderr)
        return 2
    junit_path = Path(argv[1])
    expected_path = Path(argv[2]) if len(argv) == 3 else DEFAULT_EXPECTED
    if not junit_path.is_file():
        print(f"check_skips.py: no JUnit report at {junit_path}", file=sys.stderr)
        return 1
    expected_text = expected_path.read_text() if expected_path.is_file() else ""
    result = check(junit_path.read_text(), expected_text)

    report = summary(result)
    print(report)
    if step_summary := os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(step_summary, "a") as out:
            out.write(report + "\n")
    for test, message in result.unlisted:
        if os.environ.get("GITHUB_ACTIONS"):
            print(f"::error title=Unexpected skip::{test}: {message}")
    return 0 if result.ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
