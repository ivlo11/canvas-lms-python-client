## ADDED Requirements

### Requirement: A fully seeded instance leaves no test skipped for missing data
When the integration tests run with the strict seeded-data option against an instance seeded with the full seed, a test whose seeded data is missing SHALL fail and name the data, instead of skipping. Without the option, the existing skip behavior is unchanged.

#### Scenario: Full seed
- **GIVEN** an instance seeded with the full seed
- **WHEN** the integration tests run with the strict option
- **THEN** no test is skipped for missing seeded data, including the root account rubric, the account calendar and the observer's second observee

#### Scenario: Missing data in strict mode
- **GIVEN** an instance without an account calendar visible to the admin
- **WHEN** the integration tests run with the strict option
- **THEN** the account calendar test fails with a reason naming the missing calendar

#### Scenario: Someone's own Canvas
- **GIVEN** a Canvas instance that wasn't seeded
- **WHEN** the integration tests run without the strict option
- **THEN** tests whose data is missing are skipped, as before

## MODIFIED Requirements

### Requirement: Integration tests skip when seeded data is absent
Unless the strict seeded-data option is set, an integration test whose precondition depends on seeded data SHALL be skipped, with a reason naming the missing data, when that data is not present. It SHALL NOT fail or pass vacuously.

#### Scenario: No seeded rubric
- **GIVEN** the strict seeded-data option is not set
- **WHEN** an integration test needs an active rubric and the seeded instance has none in the target context
- **THEN** the test is reported as skipped with a reason that says no rubric was found
