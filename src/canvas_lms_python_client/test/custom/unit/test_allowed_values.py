"""
Parse the enum values and float numbers Canvas returns but its docs once left out.

A consumer failed on a "Not graded" assignment and on a rubric criterion worth
``3.0`` points: the generated models rejected any value missing from the
documented enum, and any float in a field documented as ``integer``. The fork's
docs now list the values the code returns and type float columns as numbers.
Each case below is rejected by models generated before that fix.
"""

from typing import get_args, get_origin

import pytest
from pydantic import ValidationError

from canvas_lms_python_client.models import (
    Answer,
    Assignment,
    AssignmentGroupAttributes,
    AssignmentRubricRating,
    CommunicationChannel,
    CompletionRequirement,
    Conference,
    ContentExport,
    ContentMigration,
    DiscoveryPageEntry,
    EpubExport,
    GroupMembership,
    LtiDeployment,
    LtiPlacement,
    Outcome,
    OutcomeImport,
    Page,
    Progress,
    QuizStatisticsAnswerStatistics,
    RubricCriteria,
    RubricCriterion,
    Submission,
    WebZipExport,
)

# (model, JSON key, values the code returns that the docs used to omit)
ADDED_VALUES = [
    (Assignment, "grading_type", ["not_graded"]),
    (Assignment, "submission_types", ["ams", "attendance", "peer_review", "wiki_page"]),
    (CommunicationChannel, "workflow_state", ["retired"]),
    (ContentExport, "export_type", ["course_template_copy", "quizzes2", "user_data", "web_zip", "zip"]),
    (ContentExport, "workflow_state", ["deleted", "exported_for_course_copy", "waiting_for_external_tool"]),
    (ContentMigration, "workflow_state", ["queued"]),
    (EpubExport, "workflow_state", ["deleted"]),
    (GroupMembership, "workflow_state", ["deleted", "rejected"]),
    (Outcome, "calculation_method", ["standard_decaying_average"]),
    (OutcomeImport, "workflow_state", ["initializing"]),
    (Page, "editor", ["block_content_editor"]),
    (Progress, "workflow_state", ["canceled", "waiting_for_external_tool"]),
    (Submission, "submission_type", ["basic_lti_launch", "discussion_topic", "external_tool", "peer_review"]),
    (Submission, "workflow_state", ["deleted"]),
    (WebZipExport, "workflow_state", ["deleted"]),
]

# (model, JSON key) documented as integer, but Canvas stores and returns floats
NUMBER_FIELDS = [
    (Answer, "exact"),
    (Answer, "margin"),
    (Answer, "start"),
    (AssignmentGroupAttributes, "group_weight"),
    (AssignmentRubricRating, "points"),
    (CompletionRequirement, "min_score"),
    (CompletionRequirement, "min_percentage"),
    (Conference, "duration"),
    (QuizStatisticsAnswerStatistics, "weight"),
    (RubricCriteria, "points"),
    (RubricCriterion, "points"),
]

# Fields a model requires, so a payload with one field under test still parses
REQUIRED = {Answer: {"answer_text": "42", "answer_weight": 100}}

# Plain "enum" lists the generator used to drop, with values the code returns
PLAIN_ENUM_VALUES = [
    (LtiDeployment, "workflow_state", ["active", "deleted", "disabled"]),
    (LtiPlacement, "placement", ["course_navigation", "ActivityAssetProcessor", "ActivityAssetProcessorContribution"]),
    (DiscoveryPageEntry, "icon", ["okta", "canvas", "clever"]),
]


def _cases(table):
    return [
        pytest.param(model, key, value, id=f"{model.__name__}.{key}={value}")
        for model, key, values in table
        for value in values
    ]


def _attribute(model, key):
    return next(name for name, field in model.model_fields.items() if (field.alias or name) == key)


def _payload(model, key, value):
    annotation = model.model_fields[_attribute(model, key)].annotation
    is_list = any(get_origin(arg) is list for arg in get_args(annotation))
    return {key: [value] if is_list else value}


@pytest.mark.parametrize(("model", "key", "value"), _cases(ADDED_VALUES))
def test_added_value_parses(model, key, value):
    payload = _payload(model, key, value)

    assert model.from_dict(payload).to_dict()[key] == payload[key]


@pytest.mark.parametrize(
    ("model", "key"),
    [pytest.param(model, key, id=f"{model.__name__}.{key}") for model, key in NUMBER_FIELDS],
)
def test_number_field_keeps_float(model, key):
    parsed = model.from_dict({**REQUIRED.get(model, {}), key: 2.5})

    assert getattr(parsed, _attribute(model, key)) == 2.5


@pytest.mark.parametrize(("model", "key", "value"), _cases(PLAIN_ENUM_VALUES))
def test_plain_enum_value_parses(model, key, value):
    payload = _payload(model, key, value)

    assert model.from_dict(payload).to_dict()[key] == payload[key]


@pytest.mark.parametrize(
    ("model", "key"),
    [pytest.param(model, key, id=f"{model.__name__}.{key}") for model, key, _ in PLAIN_ENUM_VALUES],
)
def test_plain_enum_rejects_unknown_value(model, key):
    with pytest.raises(ValidationError):
        model.from_dict(_payload(model, key, "not_a_canvas_value"))


def test_not_graded_assignment():
    assignment = Assignment.from_dict(
        {
            "id": 101,
            "name": "Attendance check",
            "grading_type": "not_graded",
            "submission_types": ["not_graded"],
            "points_possible": None,
            "published": True,
        }
    )

    assert assignment.grading_type == "not_graded"
    assert assignment.submission_types == ["not_graded"]


def test_turned_in_discussion_submission():
    submission = Submission.from_dict(
        {
            "id": 202,
            "assignment_id": 101,
            "user_id": 7,
            "submission_type": "discussion_topic",
            "workflow_state": "submitted",
            "submitted_at": "2026-12-01T15:00:00Z",
        }
    )

    assert submission.submission_type == "discussion_topic"
    assert submission.workflow_state == "submitted"


def test_rubric_criterion_with_fractional_points():
    criterion = RubricCriterion.from_dict(
        {
            "id": "_1234",
            "description": "Clarity",
            "points": 3.0,
            "ratings": [{"id": "r1", "description": "Clear", "points": 3.0}],
        }
    )

    assert criterion.points == 3.0
    assert isinstance(criterion.points, float)
    assert criterion.ratings[0].points == 3.0
