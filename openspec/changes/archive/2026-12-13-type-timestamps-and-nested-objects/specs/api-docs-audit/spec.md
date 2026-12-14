## MODIFIED Requirements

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

## ADDED Requirements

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
