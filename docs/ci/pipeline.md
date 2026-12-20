# CI pipeline

Every pull request and every push to `main` runs [`ci.yml`](../../.github/workflows/ci.yml). It checks the hand-written code, runs the offline tests, regenerates the client from a real canvas-lms and runs the integration suite against a freshly seeded instance. The same jobs run weekly against the newest canvas-lms ([canary](#canary)) and before every release ([releasing.md](releasing.md)).

## Inputs

Everything that produces the generated client is pinned in [`generation.lock.yaml`](../../generation.lock.yaml):

- `canvas_lms.repository` and `canvas_lms.ref`: the canvas-lms code the OpenAPI spec comes from. The ref is a full commit SHA on `ivlo11/canvas-lms` `master`, or a tag that already exists in the repository; never a branch.
- `generator.image`, `generator.version` and `generator.digest`: the openapi-generator image, always pulled by digest. The version names what the digest is: a release (`v7.28.0`), or an `X.Y.Z-SNAPSHOT` build only while no release reproduces the committed code.

[`scripts/ci/read_lock.py`](../../scripts/ci/read_lock.py) checks the file and prints its inputs as `KEY=value`; every job and helper reads the lock through it.

## Jobs

```
lint ── unit (3.11 / 3.12 / 3.13) ──┐
                                    ├── integration
build-canvas ── spec+drift ─────────┘
```

| job | what it proves |
|---|---|
| `lint` | `ruff check` passes on the hand-written code: `scripts/`, `pagination.py` and `test/custom/`. The generated code is left to `spec+drift`. |
| `unit` | The offline suite (generated tests and `test/custom/unit`) passes on every Python version the package supports. Integration tests skip themselves without `--integration`. |
| `build-canvas` | A canvas-lms image exists for the lock file's commit. It pulls `ghcr.io/ivlo11/canvas-lms-ci:<commit>-<recipe>` or, on a miss, builds and pushes it. `<recipe>` hashes `ci/canvas/Dockerfile` and `scripts/ci/build_canvas.sh`, so changing how the image is built builds a new one. Pull requests from other repositories can't push, so their later jobs build again on a miss. The job summary names the canvas-lms commit. |
| `spec+drift` | The committed generated code is exactly what the pinned generator produces from that canvas-lms. It starts canvas-lms, generates `canvas.openapi.yaml` (uploaded as an artifact), regenerates `src/` in place and fails on any difference, listing the changed paths and attaching `drift.diff`. |
| `integration` | The client works against a real, seeded canvas-lms as admin, teacher, observer and student. It starts a fresh instance, seeds it, runs `pytest --integration --strict-seeded -m integration`, where missing seeded data fails a test, then fails on any skipped test that [`ci/expected-skips.txt`](../../ci/expected-skips.txt) doesn't list with a reason. The contract and probe reports for each role (`build/contract/`) and `junit.xml` are uploaded as `integration-reports`, pass or fail. |

`integration` starts only when `unit` and `spec+drift` pass. A newer push to a pull request cancels its older run; runs on `main` always finish.

### Expected skips

CI passes `--strict-seeded`, so an integration test whose seeded data is missing fails, naming the data. Listing it as an expected skip doesn't help: seed the data in [`scripts/seed/canvas_seed.rb`](../../scripts/seed/canvas_seed.rb).

Any other skip, such as one for a missing token, also fails the job unless `ci/expected-skips.txt` lists the test:

```
test_module::test_name[param] | why the seeded instance can't exercise it
```

Every entry needs a reason; the job summary shows each expected skip with it. The file lists none today. A listed test that ran instead is reported but doesn't fail the run.

## Running the jobs locally

Each job is a few commands from [`scripts/ci/`](../../scripts/ci/), run from the repository root. You need Docker and pdm.

```bash
pdm install -G dev
```

**lint and unit:**

```bash
pdm run ruff check scripts src/canvas_lms_python_client/pagination.py src/canvas_lms_python_client/test/custom
```

```bash
pdm run pytest -q
```

**build-canvas.** Read the lock file into the shell, then get the images. Locally they're named `canvas-lms-ci`, so nothing is pulled from or pushed to GHCR; the first run builds them from a fresh clone of the lock file's commit (about 3 minutes), later runs reuse them.

```bash
set -a; eval "$(python3 scripts/ci/read_lock.py)"; set +a
```

```bash
set -a; eval "$(CANVAS_IMAGE_REPO=canvas-lms-ci scripts/ci/canvas_image.sh)"; set +a
```

**spec+drift.** Start canvas-lms on `http://localhost:3000`, write its spec, and check the committed code. `check_drift.sh` rewrites `src/` and refuses to run if `src/` has uncommitted changes; on drift, `git checkout -- src && git reset -q -- src` puts it back.

```bash
scripts/ci/start_canvas.sh
```

```bash
scripts/ci/openapi_spec.sh canvas.openapi.yaml
```

```bash
scripts/ci/check_drift.sh canvas.openapi.yaml
```

**integration.** Seed, run the suite, check the skips. `seed.sh` prints the role tokens and `CANVAS_BASE_URL` as `export` lines. If your shell already sets `CANVAS_BASE_URL` for another instance, unset it first, or the seed records that URL and the tests go there.

```bash
eval "$(scripts/ci/seed.sh)"
```

```bash
pdm run pytest --integration --strict-seeded -m integration -q -rs --junitxml=junit.xml
```

```bash
python3 scripts/ci/check_skips.py junit.xml
```

**Clean up** the instance (the images stay):

```bash
docker compose -f ci/canvas/docker-compose.ci.yml down -v
```

### Why `start_canvas.sh` sets up the database first

The web app caches the database's shard layout when it boots. If it boots before `db:initial_setup` has created the tables, it caches a placeholder and rejects every API token with a 401 from then on. So `start_canvas.sh` starts Postgres and Redis, runs the setup in a one-off container, and only then starts `web`. The web health check uses `/health_prognosis`, because `/health_check` renders a page that needs compiled assets, which the CI image doesn't have.

## Moving the lock file

To generate from newer canvas-lms code, usually the new tip of `ivlo11/canvas-lms` `master`:

1. Set `canvas_lms.ref` to the full SHA (`git ls-remote https://github.com/ivlo11/canvas-lms.git refs/heads/master`).
2. Rebuild and start canvas-lms with the commands above (the image tag changes with the commit), then write the spec with `scripts/ci/openapi_spec.sh canvas.openapi.yaml`.
3. Regenerate: `scripts/ci/regenerate.sh canvas.openapi.yaml`. Review the diff under `src/`, fix or extend tests for the changes, and run the integration suite.
4. Commit the lock file and the regenerated code together. Changing the ref bumps the client's minor version at the next release ([releasing.md](releasing.md)).

Changing the generator works the same way: set `generator.version` and `generator.digest` (`docker buildx imagetools inspect openapitools/openapi-generator-cli:<tag>` shows the digest), regenerate, and commit.

## Canary

[`canary.yml`](../../.github/workflows/canary.yml) runs the same jobs every Monday at 06:17 UTC, and on demand from the Actions tab, against the tip of `ivlo11/canvas-lms` `master` instead of the lock file's ref. Its `build-canvas` summary names the tip commit.

A green canary means moving the lock file to that commit should pass as is. A red `spec+drift` usually just means `master` has moved and the client needs regenerating; a red `integration` points at an API change worth looking at before the next lock bump. The canary is never a required check and opens no issues or pull requests.

## Container images

`build-canvas` pushes two packages to GHCR: `canvas-lms-ci` and `canvas-lms-ci-postgres`. They hold only code from the public fork and its example configs; seeding happens at run time, so no data or tokens are baked in. New packages are private, which works for runs in this repository. Making both public (package settings → Change visibility) lets pull requests from other repositories pull them instead of building canvas-lms in each job.
