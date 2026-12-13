"""
Parse timestamps as datetimes and nested records as models.

The fork documented timestamps as plain strings and nested records as untyped
objects, so the client handed callers text and dicts: a due date to parse by
hand, a course's teachers as dicts. It now documents them as ``datetime`` and
as ``$ref``s to their models.

- ``fixtures/courses/student_courses.json`` was captured with the seeded
  student's token from ``GET /api/v1/courses?include[]=teachers&include[]=total_scores``.
- ``fixtures/submissions/observee_submissions.json`` is an observee's
  submissions (see ``test_submission_model.py``).

The teacher, enrollment and due-date tests fail on the models generated before
that change; the round trip and the missing due date guard the new types.
"""

import json
import pathlib
from datetime import datetime

import pytest

from canvas_lms_python_client.models import Course, CourseEnrollment, Submission, UserDisplay

FIXTURES = pathlib.Path(__file__).parent / "fixtures"

COURSES = json.loads((FIXTURES / "courses" / "student_courses.json").read_text())
SUBMISSIONS = json.loads((FIXTURES / "submissions" / "observee_submissions.json").read_text())


def _aware(value):
    return isinstance(value, datetime) and value.utcoffset() is not None


@pytest.fixture(scope="module")
def course():
    return Course.from_dict(COURSES[0])


def test_teachers_are_user_display(course):
    assert course.teachers
    assert all(isinstance(teacher, UserDisplay) for teacher in course.teachers)
    assert [teacher.display_name for teacher in course.teachers] == [
        teacher["display_name"] for teacher in COURSES[0]["teachers"]
    ]


def test_enrollments_are_course_enrollments(course):
    assert course.enrollments
    enrollment = course.enrollments[0]
    assert isinstance(enrollment, CourseEnrollment)
    assert enrollment.type == "student"
    assert (
        enrollment.computed_current_score == COURSES[0]["enrollments"][0]["computed_current_score"]
    )


def test_course_round_trips_teachers_and_enrollments(course):
    data = course.to_dict()
    assert data["teachers"][0]["display_name"] == COURSES[0]["teachers"][0]["display_name"]
    assert data["enrollments"][0]["type"] == "student"


@pytest.mark.parametrize(
    "item",
    [item for item in SUBMISSIONS if item.get("cached_due_date")],
    ids=lambda item: f"submission-{item['id']}",
)
def test_cached_due_date_is_aware_datetime(item):
    submission = Submission.from_dict(item)
    assert _aware(submission.cached_due_date)
    assert submission.cached_due_date == datetime.fromisoformat(item["cached_due_date"])


def test_submissions_without_due_date_parse():
    for item in SUBMISSIONS:
        if item.get("cached_due_date") is None:
            assert Submission.from_dict(item).cached_due_date is None
