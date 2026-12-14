"""Scratch: proves CI marks a failing unit test as a failed check. Reverted."""


def test_ci_scratch_failure():
    assert False, "deliberate failure to check that CI goes red"
