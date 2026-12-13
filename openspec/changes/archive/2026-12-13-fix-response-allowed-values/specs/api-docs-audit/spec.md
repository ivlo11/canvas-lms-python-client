# Spec Delta

## MODIFIED Requirements

### Requirement: Evidence never contains response values or credentials
Recorded evidence and findings SHALL contain only key names, JSON type names, status codes, roles and action names. The one exception is the value of a field documented with allowed values, and only when that value is a short lowercase word of letters, digits and underscores.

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

## ADDED Requirements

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
