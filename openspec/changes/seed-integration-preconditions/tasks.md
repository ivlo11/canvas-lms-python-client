# Tasks

Apply after `add-client-ci-pipeline` is merged into `main`. Commit only to `test/seed-integration-preconditions` from `main`, and push or open a PR only when asked. Tokens appear only in reports to the user. Never edit or commit the fork's `spec/manual_seeding/large_gradebook_seeds.rb`.

## 1. Find the real gaps

- [x] 1.1 Seed a fresh instance with `scripts/ci/seed.sh` and run the integration tests (D1); record each skip and its reason, and verify whether the appointment group, poll and to-do tests pass

## 2. Seed and tests (canvas-lms-python-client)

- [x] 2.1 Add the root account rubric, account calendar and second observee steps to `seed_all` (D2), plus a seed step for any gap 1.1 found; verify `--all` exits zero twice in a row on the same instance
- [x] 2.2 Update the observer tests that assume one observee (D4); verify `test_observees.py` passes, including pagination
- [x] 2.3 Move the seeded-data skips into one helper, add `--strict-seeded` to `test/custom/conftest.py`, and make the helper fail under it (D3), with a `pytester` test; verify a missing precondition fails with its reason under the option and skips without it
- [x] 2.4 Run the integration tests with `--integration --strict-seeded` on the reseeded instance; verify no skips or failures for missing data
- [x] 2.5 Pass `--strict-seeded` in the CI workflow's integration step, and document the option in the README's integration section; verify the workflow file runs pytest with it, then commit with this change's artifacts

## Workflow follow-up

- Open the client PR into `main` when asked.
- Sync the delta spec and archive the change after review.
