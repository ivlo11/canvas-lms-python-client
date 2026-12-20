# api-docs-enforcement Specification

## Purpose

Defines the checks that keep Canvas's `@API` documentation matching what the API returns as code changes, failing only on findings the exceptions file doesn't list.

## Requirements

### Requirement: Missing or malformed documentation is flagged in the changed file
A custom cop SHALL flag an `@API` action with no `@returns`, and malformed `@model` JSON, when a controller is linted.

#### Scenario: New action without a return type
- **GIVEN** a controller change adding an `@API` action with no `@returns`
- **WHEN** `script/rlint` runs on it
- **THEN** the cop reports an offense on that action

### Requirement: Documentation is checked against code
`script/api_docs_lint` SHALL report documented responses that contradict the traced code, without needing a database.

#### Scenario: Controller adds a wrapper
- **GIVEN** an action documented as a list, whose `render json:` is changed to a hash wrapper
- **WHEN** the lint runs on the change
- **THEN** it reports the contradiction and exits non-zero

#### Scenario: Shared helper changes
- **GIVEN** a change that adds a key to a helper in `lib/api/v1`
- **WHEN** the lint runs on the change
- **THEN** every documented action reaching that helper is checked, and each one whose model lacks the key is reported

### Requirement: Documentation is checked against spec responses
When enabled, the API spec suite SHALL compare responses from `raw_api_call` with the documented model and report contradictions.

#### Scenario: Spec returns an undocumented field
- **GIVEN** the response check is enabled
- **WHEN** an API spec receives a successful response with a field its model doesn't document
- **THEN** the example fails and names the action and field

#### Scenario: Check disabled
- **GIVEN** the response check is not enabled
- **WHEN** an API spec runs
- **THEN** behavior and results are unchanged

### Requirement: Checks fail only on new findings
Each check SHALL pass on any finding listed in the exceptions file, and every entry SHALL state a reason.

#### Scenario: Listed finding
- **GIVEN** a finding listed in the exceptions file with a reason
- **WHEN** a check encounters it
- **THEN** the check doesn't fail

#### Scenario: Entry without a reason
- **GIVEN** an exceptions entry with no reason
- **WHEN** a check loads the file
- **THEN** the check fails and names the entry

#### Scenario: Stale entry
- **GIVEN** an exceptions entry that no longer matches any finding
- **WHEN** the full audit runs
- **THEN** the entry is reported for removal

### Requirement: Enum values are checked against the code
`script/api_docs_lint` SHALL compare each documented enum the change can affect with the values the code gives that field, without a mapping file, a database or a Rails boot. It SHALL use the values the model declares when there are any, and otherwise the string values the code assigns to or compares with the field in the model's files and the helpers and serializers its actions reach. A constant counts when it holds strings, or other constants that hold strings.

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

#### Scenario: Constant that lists other constants
- **GIVEN** a constant named after a documented field, such as `VALID_STATES`, that lists constants holding strings, such as `STATE_HIDDEN = "hidden"`
- **WHEN** the lint or the audit reads that constant's values
- **THEN** it uses the strings those constants hold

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
The exceptions file SHALL accept the reason `not_returned` for a value the code holds that the API filters out or renames, and a check SHALL NOT fail on a value listed with it. An `undocumented_value` entry SHALL name the value it lists.

#### Scenario: Deleted submissions
- **GIVEN** an exceptions entry for the submission state `deleted` with reason `not_returned`
- **WHEN** the static check finds `deleted` in the submission's states
- **THEN** the check doesn't fail

#### Scenario: Entry without a value
- **GIVEN** an `undocumented_value` exceptions entry that names a model and field but no value
- **WHEN** a check loads the exceptions file
- **THEN** the check fails and names the entry

#### Scenario: Another value on a listed field
- **GIVEN** an exceptions entry for `FeatureFlag.state` value `aborted` with reason `not_returned`
- **WHEN** the code gives `FeatureFlag.state` the value `hidden`, which the docs lack
- **THEN** the check reports `hidden`

### Requirement: Timestamp columns are documented as datetimes
`script/api_docs_lint` SHALL report a change that documents a field as `string` when the documented model's column of that name is `datetime`, `timestamp` or `date`, or that adds such a column under a field documented as `string`. It SHALL report only what the change introduces against the base ref, and SHALL pass on a finding listed in the exceptions file.

#### Scenario: New timestamp documented as a string
- **WHEN** a change documents `Submission.cached_due_date` as `string`, and its column is `datetime`
- **THEN** the lint reports `string_should_be_datetime` for `Submission.cached_due_date` and exits non-zero

#### Scenario: Existing finding
- **WHEN** a change touches a controller whose timestamp field was already documented as `string` before the change
- **THEN** the lint reports nothing for that field

### Requirement: Values found only outside the model's code don't fail checks
A value the code search finds only by searching all of `app` and `lib`, and not in the model's files, its declarations or the helpers its actions reach, SHALL be reported as a note that never fails a check and needs no exceptions entry.

#### Scenario: Another model's states
- **GIVEN** a documented `FeatureFlag.state` whose model files hold no values for `state`, and another model that sets its `state` to `graded`
- **WHEN** the lint or the audit runs
- **THEN** `graded` is reported for `FeatureFlag.state` only as a note
- **AND** the check doesn't fail on it

### Requirement: Required fields are checked in spec responses
When the response check is enabled, an API spec SHALL fail when a successful response holds an object that lacks a field its documented model requires, unless the exceptions file lists the finding.

#### Scenario: Required field left out
- **GIVEN** the response check is enabled and `Answer` is documented as requiring `answer_weight`
- **WHEN** an API spec receives a quiz question whose answers hold `weight` and not `answer_weight`
- **THEN** the example fails and names the action, the model and the field

#### Scenario: Optional field left out
- **GIVEN** the response check is enabled
- **WHEN** an API spec receives a response without a field its model documents as optional
- **THEN** the example is unaffected
