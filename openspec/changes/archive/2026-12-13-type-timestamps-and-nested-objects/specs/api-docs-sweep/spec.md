## ADDED Requirements

### Requirement: Timestamps and nested objects are typed
After the sweep, every `string_should_be_datetime` finding SHALL be documented as `datetime`, and every `untyped_object` finding SHALL refer to its named model after review, or be listed in the exceptions file with a reason. A model whose shape differs between endpoints SHALL be split into separately named models, so each refers to what its endpoint returns.

#### Scenario: Course listing
- **WHEN** the sweep is done
- **THEN** `Course.teachers` refers to `UserDisplay`, and `Course.enrollments` refers to `CourseEnrollment`, whose `type` allows `student`, `teacher`, `ta`, `observer` and `designer`

#### Scenario: Submission due date
- **WHEN** the sweep is done
- **THEN** `Submission.cached_due_date` is documented as `datetime`

#### Scenario: Ambiguous match
- **GIVEN** an `untyped_object` finding that lists several candidate models
- **WHEN** the reviewer names one of them in the choices file and the sweep runs
- **THEN** the field refers to the chosen model; without a choice, the sweep leaves it untyped

#### Scenario: Rejected match
- **GIVEN** an `untyped_object` finding whose named model is wrong for the field
- **WHEN** it is reviewed
- **THEN** the field stays untyped and is listed in the exceptions file with a reason
