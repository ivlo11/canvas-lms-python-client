# Proposal

## Why

Every check on the client runs by hand today: a developer boots the dockerized canvas-lms fork, runs the seed script modes, copies tokens into the environment, regenerates with an unpinned `openapitools/openapi-generator-cli:latest` image, and runs pytest. Nothing records which fork commit or generator version the committed client was built from, so a regeneration can drift silently, and there is no release a consumer (such as the Canvas Home Assistant integration) can pin. The seed script, kept up to date in the fork's local, uncommitted `spec/manual_seeding/large_gradebook_seeds.rb`, is ready to move into this repo, which makes a repeatable pipeline possible now.

## What Changes

- Add a `generation.lock.yaml` that pins every input to the generated client: the canvas-lms repository (`ivlo11/canvas-lms`), one ref to generate from — a full commit SHA on its `master`, or an existing git tag — and the generator image by version and digest. No canvas-lms tag has to be created for the client.
- Copy the seed script from the fork's local `spec/manual_seeding/large_gradebook_seeds.rb` into this repo (`scripts/seed/canvas_seed.rb`) and keep it here as the single source of seeded test data, with a CI mode that runs every seed step in order and writes the role tokens to a dotenv file instead of only printing them.
- Add GitHub Actions workflows:
  - **PR / push**: lint, then offline unit tests on Python 3.11–3.13, then a regeneration drift check and integration tests against a freshly seeded canvas-lms built from the pinned canvas-lms ref.
  - **Canary (weekly + manual)**: the same build against the tip of `ivlo11/canvas-lms` `master`, reporting spec drift without failing anyone's PR.
  - **Release (on `v*` tag)**: rerun the full pipeline, build sdist and wheel, and publish a GitHub Release with the artifacts, the OpenAPI spec they were built from, and the pinned inputs.
- Cache the canvas-lms image in GHCR keyed by resolved canvas-lms commit, so only the first run per commit pays for the build.
- Define versioning: the client uses its own SemVer, starting at `0.1.0` while it is pre-PyPI, and each release records the canvas-lms repository, ref and resolved commit it was generated from. The canvas-lms side needs no fork-specific tags, so nothing breaks if the fork's changes are never accepted upstream; if they are, the lock file can switch to an upstream release tag.
- Do **not** publish to PyPI yet. Define the criteria that trigger the first PyPI release, and prepare trusted publishing so that release is a single switch.
- **BREAKING**: the package version moves from `1.0.0` to `0.1.0` at the first tagged release.

## Capabilities

### New Capabilities
- `seeded-canvas-instance`: how a disposable, seeded canvas-lms is produced from pinned inputs — the lock file, the checked-in seed script, and the machine-readable role tokens it emits.
- `continuous-integration`: which checks run on which events, in what order, and what each must prove (unit, drift, integration, canary).
- `client-releases`: how the client is versioned, tagged and released, how a release records its canvas-lms and generator inputs, and the gate for publishing to PyPI.

### Modified Capabilities
<!-- None: integration-testing's env-var contract is reused unchanged by CI. -->

## Impact

- **New files** in canvas-lms-python-client: `.github/workflows/{ci,canary,release}.yml`, `generation.lock.yaml`, `scripts/seed/` (seed script copied from the fork's local working copy; the stale untracked `scripts/` copy is deleted), `scripts/ci/` helper scripts, a `docs/ci/` folder describing the pipeline and the release checklist.
- **Changed**: `pyproject.toml` and `openapi-generator-config.yaml` (`packageVersion`), README (install from a release tag; CI badge; how to regenerate locally from the lock file).
- **canvas-lms fork**: no commits and no tags. The client is generated from `ivlo11/canvas-lms` `master`. The fork's seed script copy (`spec/manual_seeding/large_gradebook_seeds.rb`) stays uncommitted and is no longer the source of truth.
- **GitHub**: GHCR package for the cached canvas-lms image; an `ivlo11/canvas-lms-python-client` Actions permission to write packages; a `pypi` environment created but unused until the PyPI gate is met.
- **Cost / time**: the first integration run per canvas-lms commit builds the canvas-lms image (expected 30–60 min); later runs pull it and spend most time on `db:initial_setup` plus seeding.
