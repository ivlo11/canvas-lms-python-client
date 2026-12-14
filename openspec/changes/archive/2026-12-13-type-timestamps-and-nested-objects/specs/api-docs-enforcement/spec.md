## ADDED Requirements

### Requirement: Timestamp columns are documented as datetimes
`script/api_docs_lint` SHALL report a change that documents a field as `string` when the documented model's column of that name is `datetime`, `timestamp` or `date`, or that adds such a column under a field documented as `string`. It SHALL report only what the change introduces against the base ref, and SHALL pass on a finding listed in the exceptions file.

#### Scenario: New timestamp documented as a string
- **WHEN** a change documents `Submission.cached_due_date` as `string`, and its column is `datetime`
- **THEN** the lint reports `string_should_be_datetime` for `Submission.cached_due_date` and exits non-zero

#### Scenario: Existing finding
- **WHEN** a change touches a controller whose timestamp field was already documented as `string` before the change
- **THEN** the lint reports nothing for that field
