# Spec Delta

## MODIFIED Requirements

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
