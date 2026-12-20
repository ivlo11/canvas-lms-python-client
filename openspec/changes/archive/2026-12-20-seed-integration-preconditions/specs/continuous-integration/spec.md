## MODIFIED Requirements

### Requirement: Integration tests run against a seeded instance
After the offline checks and the drift check pass, CI SHALL build a seeded canvas-lms from the pinned inputs and run the integration suite with `--integration`, the strict seeded-data option and every role token set. A test whose seeded data is missing SHALL fail the run. An integration test reported as skipped SHALL fail the run unless an expected-skips file lists that test with a reason.

#### Scenario: Listed skip
- **GIVEN** the expected-skips file lists a test with a reason
- **WHEN** that test is skipped
- **THEN** the run passes and the job summary shows the test and its listed reason

#### Scenario: Full integration run
- **WHEN** offline checks and the drift check pass on a pull request
- **THEN** the integration suite runs against the seeded instance as admin, teacher, observer and student

#### Scenario: Seed gap
- **GIVEN** the seeded instance lacks data an integration test needs
- **WHEN** that test runs
- **THEN** the test fails with a reason naming the missing data, and the CI run fails

#### Scenario: Offline checks fail
- **WHEN** lint or an offline test fails
- **THEN** the integration job does not start
