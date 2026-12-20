# api-docs-sweep Specification

## Purpose

Defines how the audit's findings are fixed: in the controller documentation the client is generated from, so that every finding ends resolved or listed with a reason and the generated client parses every successful read.

## Requirements

### Requirement: Fixes are made in controller documentation
Every documentation fix SHALL be written to the `@model` or `@returns` documentation in the controllers. No correction layer SHALL be applied between the documentation and the generated spec.

#### Scenario: Wrapped list
- **GIVEN** an action documented as a list whose response and trace agree it is `{"sis_imports": [...]}`
- **WHEN** the sweep runs
- **THEN** the action's `@returns` documents the wrapper, and the generated client parses the response

#### Scenario: Float returned for a documented integer
- **GIVEN** a field documented as an integer with an observed float, such as `group_weight`
- **WHEN** the sweep runs
- **THEN** every definition of that field in that model is documented as a number

### Requirement: Types only widen
The sweep SHALL NOT narrow a documented type based on observed responses.

#### Scenario: Only whole numbers observed
- **GIVEN** a field documented as a number with only whole numbers observed
- **WHEN** the sweep runs
- **THEN** the field stays documented as a number

### Requirement: Absence does not remove documentation
The sweep SHALL NOT remove a documented field because no response contained it.

#### Scenario: Documented field never seen
- **GIVEN** a documented field that appears in no recorded response
- **WHEN** the sweep runs
- **THEN** the field stays documented and is reported for review

### Requirement: New fields require review
A field not already documented SHALL be added only after it is accepted in review. A rejected field SHALL be recorded as an exception with a reason.

#### Scenario: Field rejected in review
- **GIVEN** an undocumented field found in responses and rejected in review
- **WHEN** the sweep runs
- **THEN** the field isn't added to the documentation, and the exceptions file lists it

#### Scenario: Field accepted in review
- **GIVEN** an undocumented field accepted in review
- **WHEN** the sweep runs
- **THEN** the field is documented without an invented description, and listed as still needing one

### Requirement: Public status is not changed automatically
The sweep SHALL NOT add `@API` documentation to an action that lacks it.

#### Scenario: Undocumented action seen in traffic
- **GIVEN** an action without an `@API` tag that returned a response during a spec run
- **WHEN** the sweep runs
- **THEN** no documentation is added for it

### Requirement: Every API ends fixed or listed with a reason
After the sweep, every finding SHALL be either resolved in the documentation or listed in the exceptions file with a reason. A full audit run on the recorded evidence SHALL end with no unlisted findings and no contradicted exceptions, so a new finding is the only thing it reports.

#### Scenario: Second audit
- **GIVEN** a completed sweep
- **WHEN** the audit runs again
- **THEN** no finding remains that is unresolved and missing from the exceptions file

#### Scenario: Audit after this change
- **GIVEN** the fork's `master` after this change and evidence recorded from it
- **WHEN** `script/api_docs_audit` runs
- **THEN** it reports no unlisted findings and no contradicted exceptions, and exits zero

### Requirement: The generated client parses every successful read
Every GET that returns a successful response on the seeded instance SHALL parse through the generated client without a validation error, for each configured role.

#### Scenario: Contract check
- **GIVEN** the client regenerated after the sweep
- **WHEN** the contract test calls every reachable GET as each role
- **THEN** no call raises a validation error
- **AND** the operations it couldn't reach are reported with a reason

#### Scenario: Hidden feature flags as admin
- **GIVEN** the client regenerated after this change and a seeded site admin
- **WHEN** the contract test calls the feature flag listings for an account, a course and a user
- **THEN** each parses, including features whose state is `hidden`

#### Scenario: Quiz questions as teacher
- **GIVEN** the client regenerated after this change and a seeded teacher
- **WHEN** the contract test lists a quiz's questions and reads one of them
- **THEN** both parse, and each answer's `text` and `weight` hold what Canvas returned

#### Scenario: Answers of every question type
- **GIVEN** a quiz with one question of each type Canvas supports
- **WHEN** the client parses its question listing
- **THEN** every question parses, and each answer holds the values Canvas returned for its type, such as a string `blank_id` or a fractional `end`

### Requirement: Documented values cover what Canvas returns
After the sweep, every value the audit finds for a documented enum SHALL be in the field's allowed values and description, or listed in the exceptions file with a reason. The sweep SHALL NOT remove a documented value.

#### Scenario: Value from a response
- **GIVEN** a recorded response with an assignment whose grading type is `not_graded`
- **WHEN** the sweep runs
- **THEN** `not_graded` is added to the assignment's documented grading types and its description

#### Scenario: Value found only by searching the code
- **GIVEN** a value collected from string literals and not from a declaration or a response
- **WHEN** the sweep runs
- **THEN** the value is put on the review list and is not added until the review decides

#### Scenario: Value never seen
- **GIVEN** a documented value that no response and no code holds
- **WHEN** the sweep runs
- **THEN** the value stays documented

#### Scenario: Integer field that holds floats
- **GIVEN** an `integer_should_be_number` finding for a rubric criterion's points
- **WHEN** the sweep runs
- **THEN** the field is documented as `number`

#### Scenario: Duplicate model names
- **GIVEN** a `duplicate_model` finding with an approved new name
- **WHEN** the sweep runs
- **THEN** the second definition, its `$ref`s and its `@returns` use the new name, and every documented model name is defined once

#### Scenario: Plain enum list
- **GIVEN** a property documented with `"enum"` instead of `allowableValues`
- **WHEN** the spec is generated
- **THEN** the property has the same OpenAPI `enum` as an `allowableValues` list would give it, and the list was checked against the code first

#### Scenario: Generated client
- **GIVEN** the client regenerated after the sweep
- **WHEN** it parses a turned-in discussion submission and a "Not graded" assignment
- **THEN** neither raises a validation error, and neither does a rubric criterion worth `3.0` points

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
