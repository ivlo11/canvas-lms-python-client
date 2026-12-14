"""
Deserialize the feature flags a site admin sees, including those in the ``hidden`` state.

Canvas returns features whose state is ``hidden`` only to site admins, and the
fork's docs once listed only ``off``, ``allowed``, ``allowed_on`` and ``on``, so
the admin feature flag listings failed to parse.

``fixtures/feature_flags/account_features_site_admin.json`` is
``GET /api/v1/accounts/1/features`` as the seeded instance's site admin, cut to
three hidden features and one feature in each other state. Models generated
before the fix reject every hidden one.

The two other fields the same fork change corrected are checked here too:
``ReportParameters.enrollment_term_id`` is returned as the caller sent it, so it
can be an integer or a string such as ``active_terms``.
"""

import json
import pathlib

import pytest

from canvas_lms_python_client.models import Feature, FeatureFlag, ReportParameters

FIXTURES = pathlib.Path(__file__).parent / "fixtures" / "feature_flags"

FEATURES = json.loads((FIXTURES / "account_features_site_admin.json").read_text())


def test_fixture_holds_every_state():
    states = {item["feature_flag"]["state"] for item in FEATURES}

    assert states == {"hidden", "off", "allowed", "allowed_on", "on"}


@pytest.mark.parametrize("item", FEATURES, ids=lambda item: f"{item['feature']}-{item['feature_flag']['state']}")
def test_feature_deserializes(item):
    feature = Feature.from_dict(item)

    assert isinstance(feature.feature_flag, FeatureFlag)
    assert feature.feature_flag.state == item["feature_flag"]["state"]
    assert feature.feature_flag.hidden == item["feature_flag"]["hidden"]


def test_feature_flag_rejects_unknown_state():
    with pytest.raises(ValueError):
        FeatureFlag.from_dict({"feature": "x", "state": "disabled"})


@pytest.mark.parametrize("value", [2, "active_terms", "2,3"])
def test_report_enrollment_term_id_keeps_what_was_sent(value):
    parameters = ReportParameters.from_dict({"enrollment_term_id": value})

    assert parameters.to_dict()["enrollment_term_id"] == value
