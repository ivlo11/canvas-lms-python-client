## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Values found only outside the model's code don't fail checks
A value the code search finds only by searching all of `app` and `lib`, and not in the model's files, its declarations or the helpers its actions reach, SHALL be reported as a note that never fails a check and needs no exceptions entry.

#### Scenario: Another model's states
- **GIVEN** a documented `FeatureFlag.state` whose model files hold no values for `state`, and another model that sets its `state` to `graded`
- **WHEN** the lint or the audit runs
- **THEN** `graded` is reported for `FeatureFlag.state` only as a note
- **AND** the check doesn't fail on it
