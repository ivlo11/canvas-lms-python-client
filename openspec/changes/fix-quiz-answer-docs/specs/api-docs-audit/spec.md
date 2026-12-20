# Spec Delta

## ADDED Requirements

### Requirement: The audit reports required fields that responses leave out
The audit SHALL report `missing_required` for each field a model documents as required when a recorded successful response holds an object of that model without the field. The finding SHALL name the action, model, field and roles. An object for which no keys were recorded SHALL NOT produce a finding.

#### Scenario: Quiz question answers
- **GIVEN** the documentation at the fork's `master` before this change, where `Answer` requires `answer_text` and `answer_weight`
- **WHEN** the audit runs with a recorded teacher response whose answers hold `text` and `weight`
- **THEN** it reports `missing_required` for `Answer.answer_text` and `Answer.answer_weight`, and exits non-zero

#### Scenario: Optional field left out
- **GIVEN** a documented field that its model doesn't require
- **WHEN** the audit runs and no recorded response holds the field
- **THEN** it reports no `missing_required` finding for the field

#### Scenario: Empty list
- **GIVEN** a quiz question whose `answers` is an empty list
- **WHEN** the audit runs
- **THEN** it reports nothing for `Answer`'s required fields from that response

#### Scenario: Response with string ids
- **GIVEN** a response to a request for string ids that leaves out a required field
- **WHEN** the audit runs
- **THEN** it reports `missing_required` for the field
