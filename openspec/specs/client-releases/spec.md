# client-releases Specification

## Purpose

Defines how the client is versioned and released, how each release records the canvas-lms code and generator it was built from, and when the client is published to PyPI, so consumers can pin a known-good build and trace it back to its inputs.

## Requirements

### Requirement: The client is versioned with its own SemVer
The client version SHALL follow Semantic Versioning, independent of canvas-lms release numbering. While the major version is `0`, a change to the lock file's canvas-lms repository or ref SHALL bump the minor version, and a change that leaves the generated API surface unchanged SHALL bump only the patch version.

#### Scenario: New canvas-lms ref pinned
- **GIVEN** the latest release is `0.3.2`
- **WHEN** the next release changes the lock file's canvas-lms repository or ref
- **THEN** that release is `0.4.0`

#### Scenario: Pagination fix only
- **GIVEN** the latest release is `0.4.0`
- **WHEN** the next release changes only `pagination.py` and its tests
- **THEN** that release is `0.4.1`

### Requirement: Version is declared consistently
`pyproject.toml`, the generator config's `packageVersion` and the generated package's `__version__` SHALL hold the same version, and a release tag `vX.Y.Z` SHALL match it.

#### Scenario: Tag and package disagree
- **GIVEN** `pyproject.toml` says `0.4.0`
- **WHEN** tag `v0.4.1` is pushed
- **THEN** the release workflow fails before building, naming both versions, and publishes nothing

### Requirement: Releases do not depend on fork-only tags
A client release SHALL NOT require any tag to be created in the canvas-lms repository it is generated from. The lock file's ref SHALL be a commit SHA from `ivlo11/canvas-lms` `master`, or a tag that already exists in the named repository (such as an upstream canvas-lms release tag once the fork's changes are accepted upstream).

#### Scenario: Releasing from fork master
- **GIVEN** `ivlo11/canvas-lms` `master` has no tag at the commit to release against
- **WHEN** the lock file pins that commit's full SHA and a client release is tagged
- **THEN** the release succeeds without any tag being created in canvas-lms

#### Scenario: Fork changes accepted upstream
- **GIVEN** an upstream canvas-lms release tag contains the fork's generator changes
- **WHEN** the lock file is changed to that repository and tag
- **THEN** the next release is generated from it with no other pipeline change

### Requirement: Releases run the full pipeline
Pushing a `vX.Y.Z` tag SHALL run the offline, drift and integration checks against the tagged commit, and SHALL publish nothing unless all of them pass.

#### Scenario: Integration failure at release
- **WHEN** an integration test fails during the release workflow
- **THEN** no GitHub Release is created and no package is uploaded anywhere

### Requirement: A release records its inputs and ships its artifacts
A successful release SHALL create a GitHub Release for the tag containing the sdist, the wheel, the `canvas.openapi.yaml` the client was generated from, and notes naming the canvas-lms repository, the lock file's ref, the commit SHA it resolved to, and the generator version and digest.

#### Scenario: Release published
- **WHEN** the release workflow passes for `v0.4.0`
- **THEN** the GitHub Release `v0.4.0` has the sdist, the wheel and the spec attached
- **AND** its notes name every input from the lock file

#### Scenario: Installing a release
- **WHEN** a consumer installs `git+https://github.com/ivlo11/canvas-lms-python-client@v0.4.0` or the release's wheel
- **THEN** they get exactly the code that passed that release's checks

### Requirement: PyPI publishing is gated
The release workflow SHALL NOT upload to PyPI or TestPyPI until PyPI publishing is explicitly enabled. Once enabled, it SHALL upload only through PyPI trusted publishing from a protected `pypi` environment, never with a stored API token.

#### Scenario: Publishing not enabled
- **WHEN** a release is created while PyPI publishing is disabled
- **THEN** the workflow logs that the PyPI step was skipped and makes no request to PyPI

#### Scenario: Publishing enabled
- **GIVEN** PyPI publishing is enabled and the `pypi` environment requires approval
- **WHEN** a release passes all checks
- **THEN** the upload waits for approval and then publishes the same sdist and wheel attached to the GitHub Release
