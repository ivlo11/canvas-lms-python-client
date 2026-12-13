# Spec Delta

## ADDED Requirements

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
