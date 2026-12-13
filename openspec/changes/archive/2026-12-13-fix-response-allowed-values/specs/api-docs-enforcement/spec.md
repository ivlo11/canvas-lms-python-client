# Spec Delta

## ADDED Requirements

### Requirement: Enum values are checked against the code
`script/api_docs_lint` SHALL compare each documented enum the change can affect with the values the code gives that field, without a mapping file, a database or a Rails boot. It SHALL use the values the model declares when there are any, and otherwise the string values the code assigns to or compares with the field.

#### Scenario: Declared value added upstream
- **GIVEN** a change that adds a value to a model's `inclusion:` validator or `workflow` states
- **WHEN** the lint runs on the change
- **THEN** it reports each documented enum for that field that lacks the value, and exits non-zero

#### Scenario: Undeclared field gains a value
- **GIVEN** a change that sets a submission's type to a new string in a model or helper
- **WHEN** the lint runs on the change
- **THEN** it reports the documented enum for that field that lacks the value

#### Scenario: Unrelated change
- **GIVEN** a change that touches no model, helper, serializer or controller behind a documented enum
- **WHEN** the lint runs
- **THEN** it reports no enum findings

### Requirement: Enum values are checked in spec responses
When the response check is enabled, an API spec SHALL fail when a successful response holds a value that its field's documented allowed values leave out.

#### Scenario: Undocumented grading type
- **GIVEN** the response check is enabled and an assignment's documented grading types lack `not_graded`
- **WHEN** an API spec receives an assignment whose grading type is `not_graded`
- **THEN** the example fails and names the action, field and value

#### Scenario: Documented value
- **GIVEN** the response check is enabled
- **WHEN** an API spec receives a value its field documents
- **THEN** the example is unaffected

### Requirement: Number types and model names are checked against the code
`script/api_docs_lint` SHALL report a change that documents a field as `integer` when its column or the model's code makes it a float, and a change that defines a model name another file already defines with different properties.

#### Scenario: Float column documented as integer
- **GIVEN** a change that documents a `double precision` column's field as `integer`
- **WHEN** the lint runs on the change
- **THEN** it reports `integer_should_be_number` for the field and exits non-zero

#### Scenario: Duplicate model added
- **GIVEN** a change that adds `@model ModuleItem` in a second controller with different properties
- **WHEN** the lint runs on the change
- **THEN** it reports `duplicate_model` and exits non-zero

### Requirement: Values the API never returns are listed with their own reason
The exceptions file SHALL accept the reason `not_returned` for a value the code holds that the API filters out or renames, and a check SHALL NOT fail on a value listed with it.

#### Scenario: Deleted submissions
- **GIVEN** an exceptions entry for the submission state `deleted` with reason `not_returned`
- **WHEN** the static check finds `deleted` in the submission's states
- **THEN** the check doesn't fail
