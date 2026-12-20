# continuous-integration Specification

## Purpose

Defines the automated checks that run on this repository, which events start them and what each must prove, so that a change cannot land on the working branch with failing tests, stale generated code or an unparseable response from the seeded canvas-lms.

## Requirements

### Requirement: Offline checks run on every change
Every pull request and every push to `main` SHALL run lint and the offline test suite (generated tests and `custom/unit`) on each Python version the package declares support for. These checks SHALL NOT need network access to a Canvas instance.

#### Scenario: Pull request opened
- **WHEN** a pull request is opened or updated
- **THEN** lint and the offline test suite run on Python 3.11, 3.12 and 3.13
- **AND** any failure marks the pull request's check as failed

### Requirement: Committed generated code matches a fresh regeneration
CI SHALL regenerate the client from the pinned inputs and fail when the result differs from the committed generated files. The failure SHALL list the differing paths and attach the full diff as a run artifact.

#### Scenario: Generated code up to date
- **WHEN** regeneration from the lock file produces the committed files
- **THEN** the drift check passes

#### Scenario: Template changed without regenerating
- **GIVEN** a pull request edits a mustache template but not the generated files
- **WHEN** the drift check runs
- **THEN** it fails, naming each generated file that would change

#### Scenario: Custom files untouched
- **WHEN** the drift check regenerates the client
- **THEN** no file under `test/custom/`, `pagination.py` or any other path listed in `.openapi-generator-ignore` is compared or changed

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

### Requirement: Contract reports are kept
Each integration run SHALL save the GET contract test's `contract-<role>.json` and `probes-<role>.jsonl` reports and the generated OpenAPI spec as run artifacts, whether the run passes or fails.

#### Scenario: Failing contract run
- **WHEN** the GET contract test fails
- **THEN** the run's artifacts still include every role's contract and probe reports

### Requirement: Canary run against the generation branch tip
A scheduled weekly run, also startable by hand, SHALL repeat the drift check and integration suite against the tip of `ivlo11/canvas-lms` `master` instead of the lock file's ref. Its result SHALL NOT be a required check for any pull request.

#### Scenario: Fork master moved ahead
- **GIVEN** `ivlo11/canvas-lms` `master` has commits after the lock file's ref
- **WHEN** the canary runs
- **THEN** it reports the regeneration diff and integration results for the branch tip, naming that commit
- **AND** no pull request's checks change

### Requirement: CI holds no long-lived secrets
The PR and canary workflows SHALL need no repository secrets: the canvas-lms fork is cloned anonymously and every Canvas token comes from the run's own seeded instance. Workflows started from forks of this repository SHALL NOT receive write access to packages.

#### Scenario: Pull request from a fork
- **WHEN** a pull request from another user's fork runs CI
- **THEN** offline checks, drift and integration tests run, and the job cannot push to the GHCR image cache
