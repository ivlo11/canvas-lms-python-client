"""
What an integration test does when the seeded data it needs is missing.

Every check for seeded data goes through `missing_data`: it skips the test, or fails
it when pytest runs with `--strict-seeded`, as CI does against a fully seeded
instance. Skips for missing credentials don't belong here; they stay skips.
"""

from typing import List, NoReturn, Optional, TypeVar

import pytest

from canvas_lms_python_client.models.user import User

T = TypeVar("T")

# Set from --strict-seeded by conftest.py's pytest_configure
strict = False


def missing_data(reason: str) -> NoReturn:
    """Skip the test with this reason, or fail it under --strict-seeded."""
    if strict:
        pytest.fail(reason, pytrace=False)
    pytest.skip(reason)


def require(items: List[T], missing: str, seed_option: Optional[str] = None) -> List[T]:
    """Return the items; when there are none, report the missing data.

    `seed_option` names the seed script option that creates the data.
    """
    if not items:
        hint = f" (run the seed script with {seed_option})" if seed_option else ""
        missing_data(f"no {missing} found in the seeded Canvas instance{hint}")
    return items


def seeded_observees(observees: List[User], student_id: Optional[int]) -> List[User]:
    """The observees whose data a test checks.

    The seeded student when its id is known, because the observer's other observees have
    no submissions of their own; otherwise every observee.
    """
    if student_id is None:
        return observees
    return require(
        [observee for observee in observees if observee.id == student_id],
        f"observee with the student token's user id ({student_id})",
    )
