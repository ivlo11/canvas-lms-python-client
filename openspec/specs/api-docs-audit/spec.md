# api-docs-audit Specification

## Purpose

Defines how Canvas's `@API` documentation is audited against what the API returns: every documented action gets a findings record built from recorded responses, GET probes and a trace of its code, with no response values or credentials kept.

## Requirements

### Requirement: Every documented action has a findings record
The audit SHALL produce one record for every action tagged `@API`, with an evidence status of verified, static or none.

#### Scenario: Action with a recorded response
- **GIVEN** a documented action that returned a successful response during a spec run or a GET probe
- **WHEN** the audit runs
- **THEN** its status is verified

#### Scenario: Action with only a code trace
- **GIVEN** a documented action with no recorded successful response and a usable trace of its code
- **WHEN** the audit runs
- **THEN** its status is static

#### Scenario: Action with no evidence
- **GIVEN** a documented action with no recorded response and no usable trace
- **WHEN** the audit runs
- **THEN** it still appears in the findings with status none

### Requirement: Evidence never contains response values or credentials
Recorded evidence and findings SHALL contain only key names, JSON type names, status codes, roles and action names. Key names and type names MAY be recorded for keys inside objects and arrays of objects. A string MAY be marked as having the shape of an ISO 8601 timestamp, without its value. The one exception is the value of a field documented with allowed values, and only when that value is a short lowercase word of letters, digits and underscores.

#### Scenario: Response containing a token
- **GIVEN** a response whose body contains a token value
- **WHEN** the response is recorded
- **THEN** the record holds the key name and its type, and not the value

#### Scenario: Value of a documented enum field
- **GIVEN** a response whose `grading_type`, a field documented with allowed values, is `not_graded`
- **WHEN** the response is recorded
- **THEN** the record holds `not_graded` for that field

#### Scenario: Free text in a documented enum field
- **GIVEN** a response whose documented enum field holds a value with spaces or capitals
- **WHEN** the response is recorded
- **THEN** the record holds the field's type, and not the value

#### Scenario: Timestamp string
- **GIVEN** a response whose `cached_due_date` is `2026-10-18T14:19:41Z`
- **WHEN** the response is recorded
- **THEN** the record marks the field as a timestamp string, and does not hold the value

#### Scenario: Date string
- **GIVEN** a response whose field holds `2026-10-18`
- **WHEN** the response is recorded
- **THEN** the record marks the field as a date string, and does not hold the value

#### Scenario: Nested object
- **GIVEN** a course whose `teachers` entries hold `id`, `display_name` and `avatar_image_url`
- **WHEN** the response is recorded
- **THEN** the record holds those key names and their types under `teachers`, and none of their values

### Requirement: Reads are probed as each role and writes come only from specs
The audit SHALL probe GET operations as each configured role against the seeded instance, and SHALL NOT send POST, PUT, PATCH or DELETE requests to it.

#### Scenario: Evidence for a write
- **GIVEN** a documented POST action
- **WHEN** the audit gathers evidence
- **THEN** any response evidence comes from the spec suite

#### Scenario: Findings by role
- **GIVEN** responses recorded as a student and as an observer
- **WHEN** the findings are filtered by a role
- **THEN** only actions with a successful response for that role are listed as verified for it

### Requirement: The audit finds the known bugs
The audit SHALL find every benchmark bug in the design when run against the documentation from before the fixes.

#### Scenario: Benchmark run
- **GIVEN** the documentation at `upstream/master`
- **WHEN** the audit runs without manual input
- **THEN** each benchmark bug appears in the findings, or is reported as a named miss

### Requirement: String-ID responses don't produce type conflicts
Responses to requests that ask for string IDs SHALL NOT be used to compare field types.

#### Scenario: Spec requesting string IDs
- **GIVEN** a spec that requests `application/json+canvas-string-ids`
- **WHEN** its response is compared with an `id` documented as an integer
- **THEN** no type conflict is reported

### Requirement: The audit reports enum values the documentation lacks
The audit SHALL report each value that a response or the code gives a documented enum field and its allowed values leave out, naming the model, field, value and source.

#### Scenario: Known gaps
- **GIVEN** the documentation at the fork's `master` before this change
- **WHEN** the audit runs with recorded spec responses
- **THEN** it reports `not_graded` for an assignment's grading type, `wiki_page` for its submission types, and `discussion_topic` and `basic_lti_launch` for a submission's type

#### Scenario: Integer field that holds floats
- **GIVEN** a field documented as `integer` whose column is `double precision`, or which the model sets with `to_f`
- **WHEN** the audit runs, even with responses that only held whole numbers
- **THEN** it reports `integer_should_be_number` for the field, naming the column or the code as the source

#### Scenario: Model name defined twice
- **GIVEN** two controllers that each define `@model ModuleItem` with different properties
- **WHEN** the audit runs
- **THEN** it reports `duplicate_model` for `ModuleItem`, naming both files

#### Scenario: Documented model with no Canvas model
- **GIVEN** a documented enum whose model has no Canvas model class of the same name
- **WHEN** the audit runs
- **THEN** the enum is counted as unchecked, and no finding fails for it

### Requirement: The audit reports timestamps documented as plain strings
The audit SHALL report `string_should_be_datetime` for a field documented as `string` when the documented model's column of that name is `datetime`, `timestamp` or `date`, or when every recorded value of the field is a timestamp string. The finding SHALL name the model, the field and the evidence: the column or the responses.

#### Scenario: Timestamp column
- **GIVEN** `Submission.cached_due_date` is documented as `string` and the submissions table's `cached_due_date` column is `datetime`
- **WHEN** the audit runs
- **THEN** it reports `string_should_be_datetime` for `Submission.cached_due_date`, citing the column

#### Scenario: Timestamps seen only in responses
- **GIVEN** a field documented as `string` with no column, whose recorded values are all timestamp strings
- **WHEN** the audit runs
- **THEN** it reports `string_should_be_datetime`, citing the responses

#### Scenario: Mixed strings
- **GIVEN** a field documented as `string` with no column, where some recorded values are not timestamp strings
- **WHEN** the audit runs
- **THEN** it reports nothing for that field

### Requirement: The audit reports untyped objects that match a model
The audit SHALL report `untyped_object` for a field documented as `object`, or as an array of `object`, when every key recorded inside it is a property of a documented model. The finding SHALL name that model, or, when more than one model holds every recorded key, list every such model as a candidate for review. When no model holds every recorded key, the audit SHALL report nothing for the field.

#### Scenario: One matching model
- **GIVEN** `Assignment.course` is documented as `object`, and its recorded keys are all properties of `Course` and of no other model
- **WHEN** the audit runs
- **THEN** it reports `untyped_object` for `Assignment.course`, naming `Course`

#### Scenario: Course teachers
- **GIVEN** `Course.teachers` is documented as an array of `object`, and its recorded keys are all properties of `UserDisplay`, `User`, `UserProgress` and `MultipleGradeableStudent`
- **WHEN** the audit runs
- **THEN** it reports `untyped_object` for `Course.teachers`, listing those four models as candidates

#### Scenario: No matching model
- **GIVEN** a field documented as `object` whose recorded keys no single model holds
- **WHEN** the audit runs
- **THEN** it reports nothing for that field

### Requirement: Responses overrule not_returned exceptions
The audit SHALL report `contradicted_exception` for each `not_returned` exceptions entry whose value a recorded response holds for the same model and field. It SHALL NOT treat the response's `undocumented_value` finding as listed by that entry, and SHALL exit non-zero while any is reported.

#### Scenario: Hidden feature flag
- **GIVEN** an exceptions entry for `FeatureFlag.state` value `hidden` with reason `not_returned`
- **WHEN** the audit runs with a recorded admin response whose feature flag state is `hidden`
- **THEN** it reports `contradicted_exception` for the entry and `undocumented_value` for `hidden`
- **AND** exits non-zero

#### Scenario: Value no response holds
- **GIVEN** an exceptions entry for the submission state `deleted` with reason `not_returned`
- **WHEN** the audit runs and no recorded response holds `deleted`
- **THEN** it reports nothing for the entry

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
