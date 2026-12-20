# Design

## Context

See proposal.md – Why. Facts that shape the approach:

- **Generated code is committed.** `api/`, `models/`, `docs/` and the generated tests are tracked (164 files under `api/` alone). `.openapi-generator-ignore` protects `pagination.py` and `test/custom/`. So CI must verify the committed code, not just produce its own.
- **The spec needs a database.** `rake doc:openapi` loads routes through `TokenScopes`, so even the spec step needs a booted canvas-lms with Postgres. There is no shortcut that skips the container.
- **canvas-lms in Docker is heavy.** The dev `Dockerfile` (Ruby 3.4 + Node 20 on `instructure/ruby-passenger`) does not bake in gems; `docker-compose.override.yml` mounts them as a volume and `docker_dev_setup.sh` installs them, copies `docker-compose/config/*.yml` into `config/`, and runs `db:initial_setup` interactively. A standard GitHub runner has 4 vCPU, 16 GB RAM and limited disk.
- **The seed script** is maintained in the canvas-lms fork's local, uncommitted `spec/manual_seeding/large_gradebook_seeds.rb` (953 lines as of 2026-12-13, with the same modes as before). An untracked copy sits in this repo at `scripts/openapi-client-integration-tests-large_gradebook_seeds.rb`; it matches the fork today but is not the source. The script is a `rails runner` script with one mode per run (`--tokens`, `--audit-data`, `--contract-data`, …). It prints tokens in colour; the observer token has a random suffix, and no mode emits the admin or teacher token the harness needs.
- **The generator is unpinned.** Past regenerations used `openapitools/openapi-generator-cli:latest`; `src/.openapi-generator/VERSION` reads `7.27.0-SNAPSHOT`.
- **Fork state.** `ivlo11/canvas-lms` is public. Its `master` is the branch the client is generated from: 5 squash-merged PRs (generator fix, docs audit, docs sweep, docs enforcement, duplicate returns) on top of upstream `master` of 2026-04-30 (`git describe` → `release/2026-05-20.1-127`), currently `d18128fec3d`, with no tags of its own. The fork mirrors ~34k upstream tags under `release/*` and `v*`. The fork's changes may or may not be accepted upstream. The fork must not gain commits for the seed script or the generated YAML.
- **Nothing is published.** `pyproject.toml` and `packageVersion` both say `1.0.0`; README installs from `git+https`.

## Goals / Non-Goals

**Goals:**
- One command path, shared by local runs and CI, from lock file → seeded instance → spec → regenerated client → tests.
- A PR on the client is green only if unit tests, drift and integration all pass.
- Integration runs after the first per fork commit take minutes, not an hour.

**Non-Goals:**
- CI for the canvas-lms fork itself (its existing `api_docs.yml` stays as is).
- Auto-committing regenerated code. CI reports drift; a human regenerates and commits.
- Auto-opening PRs that change the lock file's ref. The canary reports; bumping stays manual for now.
- Publishing to PyPI in this change.

## Decisions

### D1. Pin a commit or tag, not "fresh master"
CI checks out the ref in `generation.lock.yaml`, never a moving branch. A fresh clone of a moving branch would make the same client commit pass Monday and fail Tuesday, and a red build would not say whether the client or the fork changed. The "fresh" signal still exists: the weekly **canary** runs the same pipeline against the tip of `ivlo11/canvas-lms` `master` and reports, without blocking PRs.

```yaml
# generation.lock.yaml
canvas_lms:
  repository: https://github.com/ivlo11/canvas-lms.git
  ref: d18128fec3d…               # full 40-char SHA on master, or an existing tag
generator:
  image: openapitools/openapi-generator-cli
  version: v7.x.y
  digest: sha256:…
```

The ref is one field holding either a full commit SHA or a tag name; `scripts/ci/read_lock.py` tells them apart (40 hex characters is a SHA, anything else must resolve as `refs/tags/<ref>` via `git ls-remote`) and rejects branch names. Day to day the ref is a SHA on fork `master`, which has no tags. A tag is for when a published tag already describes the code, for example an upstream `release/*` tag after Instructure accepts the fork's changes; then `repository` changes to `instructure/canvas-lms` and nothing else in the pipeline does.

*Alternative:* create client-specific tags in the fork (`openapi/YYYY.MM.DD`). Rejected: those tags only exist in the fork, so if the upstream PRs are not accepted the client depends on a naming scheme nobody else uses, and if they are, the tags are stranded. The lock file is the record instead.

*Alternative:* store both a tag and its SHA and fail if they diverge. Rejected for now as extra ceremony: when the ref is a tag, every run and release records the SHA it resolved to (spec: *Ref is a tag*), so a moved tag is visible after the fact.

### D2. Client owns all CI; the fork only gets tags
Workflows, the seed script, the compose override and the CI Dockerfile all live in this repo. The fork receives no commits and no tags. This respects the rule that fork commits hold only generator code, its specs and controller doc fixes, and keeps those commits upstreamable.

*Alternative:* a workflow in the fork that builds and pushes the canvas-lms image on tag. Faster cache warm-up, but adds non-upstreamable commits to the fork.

### D3. Build once per fork commit, cache in GHCR
A `build-canvas` job checks out canvas-lms at the lock file's ref, builds `ci/canvas/Dockerfile` (in this repo: `FROM` the fork's own `Dockerfile` build, then `bundle install` baked in, configs copied from `docker-compose/config/*.yml`, no asset compilation), and pushes `ghcr.io/ivlo11/canvas-lms-ci:<resolved-sha>`. Later jobs first try `docker pull` on that tag and build only on a miss. PRs from other forks can pull but not push (spec: *CI holds no long-lived secrets*), so they build locally on a miss.

Each integration run then starts Postgres + Redis + the cached web image with `ci/canvas/docker-compose.ci.yml` (ports mapped to `localhost:3000`, no dinghy/`canvas.docker`), runs `db:create db:initial_setup` non-interactively using `CANVAS_LMS_ADMIN_EMAIL`, `CANVAS_LMS_ADMIN_PASSWORD`, `CANVAS_LMS_ACCOUNT_NAME` and `CANVAS_LMS_STATS_COLLECTION=opt_out`, then seeds.

*Alternative:* also snapshot the seeded database into an image. Saves several minutes per run but means the seed script no longer runs on every PR, which hides seed regressions. Revisit only if run time hurts (Open Questions).

*Alternative:* skip Docker and use `ruby/setup-ruby` + service containers. Canvas's native setup (system packages, Postgres extensions, Node) is more fragile than its supported Docker path.

### D4. Seed script: one full-seed entry point plus a dotenv writer
Copy the fork's local `spec/manual_seeding/large_gradebook_seeds.rb` to `scripts/seed/canvas_seed.rb` (not `origin/master`'s version, which is upstream's and lacks every client mode), delete the stale untracked `scripts/openapi-client-integration-tests-large_gradebook_seeds.rb`, and commit the copy unchanged before editing it, so the CI changes show as their own diff. From then on this repo's copy is the one maintained. Then add `--all --env-file PATH`:
1. run, in order, the default (`speedgrader`) seed, then `--tokens`, `--grading-scheme`, `--audit-data`, `--media-objects`, `--rubric-locations`, `--module-progress`, `--course-pacing`, `--conversation-batch`, `--discussion-entries`, `--audit-events`, `--todo-items`, `--contract-data`;
2. ensure a fixed-value token for the initial admin, a seeded teacher, the oldest observer and its observee, using the existing `ensure_dev_token` pattern so reruns reprint the same values;
3. write `CANVAS_BASE_URL`, `CANVAS_ADMIN_API_TOKEN`, `CANVAS_TEACHER_API_TOKEN`, `CANVAS_API_TOKEN`, `CANVAS_STUDENT_API_TOKEN` to the file.

The default mode currently creates new parents, courses and students on each run, so `--all` guards it with an "already seeded" marker to meet the rerun scenario. `scripts/ci/seed.sh` copies the script into the container, runs it with `rails runner`, then emits `::add-mask::` for each value and appends the file to `$GITHUB_ENV`. The existing per-mode flags stay for local use.

Fixed-value tokens are guessable. That is acceptable because they exist only on disposable, never-exposed instances; the script's header comment is updated to say so now that it is public.

### D5. Job graph

```
lint ─┬─ unit (3.11 / 3.12 / 3.13) ─┐
      │                             ├─ integration ─(on v* tag)─ release
build-canvas ── spec+drift ─────────┘
```

- `build-canvas` runs in parallel with `lint`/`unit` (it is the long pole).
- `spec+drift`: boot the instance, `rake doc:openapi[/tmp/canvas.openapi.yaml]`, regenerate with the pinned image into a clean copy of `src/`, then `git diff --exit-code` on generated paths. Diff and spec are uploaded as artifacts.
- `integration`: needs `unit` and `spec+drift`; boots a fresh instance (separate job, so a failed drift run doesn't leave seeded state behind), seeds, runs `pdm run pytest --integration -m integration`, then a small check that fails on any skip not listed in `ci/expected-skips.txt`. Contract and probe reports are uploaded `if: always()`.
- Concurrency group per ref with cancel-in-progress for PRs only.

### D6. Versioning
- **Client:** SemVer, starting at `0.1.0` on the first tag (spec: *The client is versioned with its own SemVer*). `0.x` because the generated surface still changes with every docs fix; `1.0.0` is reserved for the first PyPI release (D7). The version is set in `pyproject.toml` and `openapi-generator-config.yaml`, and the release workflow checks both plus the generated `__version__` against the tag.
- **canvas-lms:** no versioning of its own for the client's sake. A release's notes name the repository, the lock file's ref and the commit it resolved to, which is enough to rebuild it. Changing the repository or ref bumps the client's minor version.

*Alternative:* CalVer for the client mirroring upstream (`2026.5.20`). Rejected: the fork is not based on an upstream release tag (it sits between them), and client-only fixes would need a fourth component.

*Alternative:* fork tags reusing upstream names (`release/2026-05-20.1-fork.3`). Rejected for the same reason as fork tags in D1, and it would also be confused with the ~34k mirrored upstream tags.

### D7. PyPI: not yet, but ready
Publish to PyPI only when all of these hold:
1. The API docs sweep is on `ivlo11/canvas-lms` `master` (it is, as of `d18128fec3d`) and the GET contract test passes for all four roles with an empty or justified expected-skips list.
2. A real consumer needs it — concretely, the Canvas Home Assistant integration. HA requires integration dependencies to be published on PyPI with releases built by CI, so this is the natural trigger.
3. The package name `canvas-lms-python-client` (or a chosen alternative) is confirmed available.

Until then, releases are GitHub Releases installable by tag. The release workflow already contains a `publish-pypi` job using `pypa/gh-action-pypi-publish` with OIDC trusted publishing in a `pypi` environment that requires approval, gated on a repository variable `PYPI_PUBLISH == 'true'` (spec: *PyPI publishing is gated*). Enabling it is: register the trusted publisher on PyPI, set the variable, tag `v1.0.0`.

*Alternative:* publish `0.x` to TestPyPI on every release now. Cheap rehearsal, but registering on TestPyPI is an external account action the user should choose; left as an Open Question.

## Risks / Trade-offs

- [canvas-lms image build exceeds runner disk or 6 h job limit] → spike first (task 1); free disk with the usual cleanup of preinstalled SDKs; fall back to a larger runner or the fork-side build (D2 alternative). **Spike result (2026-12-13, `ubuntu-24.04` standard runner, fork `b4c31b0`):** fits easily. An uncached build takes ~2 min (fork `Dockerfile` 41–68 s, then source and `bundle install` 74–99 s); the image is 2.3 GB. The runner starts with 88 GB free of 145 GB and the whole job adds ~28 GB, so the SDK cleanup (130–217 s) is unnecessary and is dropped.
- [`db:initial_setup` or `doc:openapi` needs compiled assets or more services] → spike verifies; add only the missing service to the CI compose file. **Spike result:** neither needs assets or another service. `db:create db:initial_setup` takes 11–17 s and `doc:openapi` 22–25 s (2.9 MB spec). One ordering trap: the web container's app boots before the tables exist and caches a dummy shard, after which every token gets a 401. The spike restarted `web` after setup; `scripts/ci/start_canvas.sh` instead runs `db:initial_setup` in a one-off container before `web` starts, and the compose file sets `DISABLE_SPRING=1` so no preloaded process keeps pre-setup state. Canvas's `/health_check` page needs compiled assets, so the web health check uses `/health_prognosis`.
- [Seed `--all` takes too long] → measure in spike; reorder or merge modes; database-snapshot image as a later optimisation. **Spike result:** `--all` takes 82–91 s and the first API request after it succeeds within 2 s; the integration suite takes ~2 min 15 s. The whole spike job (no cache) took 9 min 36 s, so a snapshot image is not needed.
- [Generator digest differs from what produced the committed code] → the first drift run against the pinned digest decides; if it diffs, regenerate once in a dedicated commit before enabling the required check.
- [A tag ref is moved or deleted in the canvas-lms repository] → the run fails at checkout or records a different SHA than the previous release; prefer SHAs on fork `master` and use tags only for upstream releases.
- [Canary noise] → canary failures open nothing automatically and are not required checks.
- [GHCR image is public and holds canvas-lms + seeded config] → image contains only code from the public fork and example configs; no seeded data or tokens are baked in (seeding happens at run time).

## Migration Plan

1. Land the lock file, seed changes and workflows with `integration` as a non-required check.
2. Once three consecutive PR runs are green, mark `unit`, `spec+drift` and `integration` required on `main`.
3. Reset the version to `0.1.0` and push `v0.1.0`; the lock file already pins the fork commit (D1), so the fork gets no tag.
Rollback: delete or disable the workflow files; nothing outside this repo depends on them.

## Open Questions

- Should `0.x` releases also go to TestPyPI as a rehearsal?
- Is a seeded-database snapshot image worth it once real run times are known?
- Should the canary eventually open a PR that bumps the lock file when it is green?
