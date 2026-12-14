## MODIFIED Requirements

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
