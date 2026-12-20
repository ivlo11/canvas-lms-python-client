# seeded-canvas-instance Specification

## Purpose

Produces a disposable canvas-lms instance, seeded with the client's test data, from inputs this repository pins, so that the OpenAPI spec, the regenerated client and the integration tests can be reproduced on any machine or CI runner.

## Requirements

### Requirement: Generation inputs are pinned in the repository
The repository SHALL contain one lock file that names the canvas-lms repository, one canvas-lms ref (either a full 40-character commit SHA or an existing git tag in that repository), and the generator container image by version and content digest. Every regeneration and seeded-instance build, local or in CI, SHALL use only the inputs the lock file names. The lock file SHALL NOT name a branch.

#### Scenario: Ref is a commit
- **GIVEN** the lock file's ref is commit `d18128fec3d…` from `ivlo11/canvas-lms` `master`
- **WHEN** a seeded instance is built
- **THEN** canvas-lms is checked out at that commit, not at the tip of `master`

#### Scenario: Ref is a tag
- **GIVEN** the lock file's ref is an existing tag, such as an upstream canvas-lms release tag
- **WHEN** a seeded instance is built
- **THEN** canvas-lms is checked out at the commit the tag resolves to, and the run records that commit SHA

#### Scenario: Ref names a branch or does not exist
- **WHEN** the lock file's ref is a branch name, an abbreviated SHA, or a tag or commit the repository does not have
- **THEN** the build fails before checkout with a message naming the ref and saying it must be a full commit SHA or an existing tag

#### Scenario: Repository switched
- **WHEN** the lock file's repository is changed to another canvas-lms repository, such as `instructure/canvas-lms`
- **THEN** the next build uses that repository with the lock file's ref, and nothing else in the pipeline changes

#### Scenario: Generator pinned by digest
- **WHEN** the client is regenerated
- **THEN** the generator image is pulled by the digest in the lock file, never by a tag such as `latest`
- **AND** the lock file's generator version names that digest's build: a release such as `v7.28.0`, or an `X.Y.Z-SNAPSHOT` build only while no release reproduces the committed code

### Requirement: The seed script lives in this repository
The script that seeds canvas-lms test data SHALL be versioned in this repository, and seeded instances SHALL be built only from this copy. The checked-in copy SHALL start from the canvas-lms fork's local, uncommitted `spec/manual_seeding/large_gradebook_seeds.rb`. After that, this repository's copy is the only one maintained, and the canvas-lms fork SHALL NOT need a committed seed script.

#### Scenario: Initial copy
- **WHEN** the seed script is first added to this repository
- **THEN** its content before any CI changes is byte-for-byte the canvas-lms fork's local `spec/manual_seeding/large_gradebook_seeds.rb`

#### Scenario: Seeding a fresh instance
- **WHEN** a seeded instance is built from a canvas-lms checkout
- **THEN** the seed script is copied from this repository into the canvas-lms container and run there
- **AND** no seed script from the canvas-lms checkout is run

### Requirement: Full seeding runs as one step
The seed script SHALL offer a single invocation that runs every seed mode the integration tests depend on, in dependency order, against an instance that has only had its initial database setup. Running it twice on the same instance SHALL NOT fail.

#### Scenario: Fresh database
- **GIVEN** an instance whose database has only had initial setup
- **WHEN** the full-seed invocation runs
- **THEN** it exits zero, and the data each integration test's seeded precondition names is present

#### Scenario: Rerun
- **WHEN** the full-seed invocation runs a second time on the same instance
- **THEN** it exits zero

### Requirement: Role tokens are emitted machine-readably
The full-seed invocation SHALL write a dotenv file containing `CANVAS_BASE_URL` and one token for each of the admin, teacher, observer and student roles, under the variable names the integration harness reads. The file SHALL contain only `NAME=value` lines and no terminal colour codes.

#### Scenario: Tokens file written
- **WHEN** the full-seed invocation is given an output path
- **THEN** that file holds `CANVAS_BASE_URL`, `CANVAS_ADMIN_API_TOKEN`, `CANVAS_TEACHER_API_TOKEN`, `CANVAS_API_TOKEN` (observer) and `CANVAS_STUDENT_API_TOKEN`, each a token that authenticates against the seeded instance

#### Scenario: Tokens never reach logs
- **WHEN** the full-seed invocation runs in CI
- **THEN** each token is registered as a masked secret before any later step runs, so it is not printed in the job log

### Requirement: The OpenAPI spec is generated from the seeded instance's code
The OpenAPI spec used for regeneration SHALL be produced by the canvas-lms `doc:openapi` task run inside the pinned canvas-lms build, and SHALL be kept as a build output of the run.

#### Scenario: Spec available to later steps
- **WHEN** the seeded instance is built
- **THEN** the generated `canvas.openapi.yaml` is available to the regeneration step and is saved as a run artifact
