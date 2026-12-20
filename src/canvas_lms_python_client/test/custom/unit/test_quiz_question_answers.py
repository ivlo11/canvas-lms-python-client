"""
Parse the answers of every quiz question type.

Canvas stores each question type's answers under its own keys. The fork's docs
once required ``answer_text`` and ``answer_weight``, the names used to write an
answer, so any question whose answers came back as ``text`` and ``weight``
failed to parse. They also typed ``blank_id`` and ``end`` as integers and left
out the keys of matching and formula questions.

``fixtures/quizzes/questions_every_type.json`` is
``GET /api/v1/courses/:course_id/quizzes/:quiz_id/questions`` as the seeded
teacher, for a quiz with one question of each type. The multiple answers and
essay questions were last updated with a form-encoded body, as Canvas's quiz
editor sends, which stores their ids, and the essay's weight, as strings.
"""

import json
import pathlib

import pytest

from canvas_lms_python_client.models import Answer, QuizQuestion

FIXTURES = pathlib.Path(__file__).parent / "fixtures" / "quizzes"

QUESTIONS = json.loads((FIXTURES / "questions_every_type.json").read_text())

# The values each type's answers hold, besides id, text, weight and comments
EXPECTED = {
    "multiple_choice_question": [{"text": "a", "html": "<b>a</b>", "weight": 100}, {"text": "b", "weight": 0}],
    "multiple_answers_question": [{"id": "1234", "text": "a", "weight": 100}],
    "true_false_question": [{"text": "True", "weight": 100}, {"text": "False", "weight": 0}],
    "short_answer_question": [{"text": "a", "weight": 100}],
    "missing_word_question": [{"text": "a", "weight": 100}, {"text": "b", "weight": 0}],
    "fill_in_multiple_blanks_question": [{"text": "red", "blank_id": "color"}],
    "multiple_dropdowns_question": [
        {"text": "red", "weight": 100, "blank_id": "color"},
        {"text": "blue", "weight": 0, "blank_id": "color"},
    ],
    "matching_question": [
        {"left": "Utah", "left_html": "<b>Utah</b>", "right": "Salt Lake City", "weight": None}
    ],
    "numerical_question": [
        {"numerical_answer_type": "exact_answer", "exact": 4, "margin": 0.5},
        {"numerical_answer_type": "precision_answer", "approximate": 1.25, "precision": 3},
        {"numerical_answer_type": "range_answer", "start": 1, "end": 10.5},
    ],
    "calculated_question": [{"answer": 7.5, "weight": 100, "text": None}],
    "essay_question": [{"id": "1234", "answer_text": "a", "answer_weight": "100", "weight": None}],
    "file_upload_question": [],
    "text_only_question": [],
}


def by_type(question_type):
    return next(item for item in QUESTIONS if item["question_type"] == question_type)


def test_fixture_holds_every_type():
    assert {item["question_type"] for item in QUESTIONS} == set(EXPECTED)


def plain(value):
    """The value itself, also for id and answer_weight, which hold an integer or a string."""
    return getattr(value, "actual_instance", value)


@pytest.mark.parametrize("question_type", EXPECTED)
def test_answers_parse(question_type):
    question = QuizQuestion.from_dict(by_type(question_type))

    assert all(isinstance(answer, Answer) for answer in question.answers)
    values = [
        {field: plain(getattr(answer, field)) for field in expected}
        for answer, expected in zip(question.answers, EXPECTED[question_type], strict=True)
    ]
    assert values == EXPECTED[question_type]


@pytest.mark.parametrize("question_type", EXPECTED)
def test_answers_keep_every_value(question_type):
    item = by_type(question_type)
    answers = QuizQuestion.from_dict(item).to_dict()["answers"]

    for answer, sent in zip(answers, item["answers"], strict=True):
        assert {key: answer.get(key) for key in sent} == sent


def test_formula_variables():
    (answer,) = QuizQuestion.from_dict(by_type("calculated_question")).answers

    # y isn't declared by the question, so Canvas doesn't format its value
    assert [(variable.name, variable.to_dict()["value"]) for variable in answer.variables] == [
        ("x", "2.5"),
        ("y", 5.0),
    ]
