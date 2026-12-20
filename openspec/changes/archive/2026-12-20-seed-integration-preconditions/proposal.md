# Proposal

## Why

Against the local seeded Canvas, 10 integration tests skip because the data they need isn't there. Their models are never parsed from a live response:

| Skipped test needs | Count | What the CI seed (`add-client-ci-pipeline`, `--all`) does |
|---|---|---|
| a manageable appointment group | 2 | creates one in contract data |
| a poll owned by the admin | 3 | creates one for each account admin |
| a due-soon assignment and planner note, and a to-do item, for the student | 2 | creates them in the to-do step |
| a rubric in the root account | 1 | creates a course rubric only |
| an account calendar visible to the admin | 1 | creates nothing |
| an observer with at least two observees | 1 | links each observer to one student |

The first three rows should pass once the instance is seeded with `--all`. The local instance was seeded mode by mode, which is one more reason to rely on the full seed. The last three are gaps in the seed itself.

`integration-testing` lets a test skip when data is absent. That's right for someone's own Canvas, but on the seeded instance a skip means the test proves nothing, so a fully seeded run should have none.

## What Changes

- The seed script adds three steps to `--all`, each one safe to rerun:
  - a rubric in the root account;
  - the root account made visible as an account calendar;
  - a second student linked to the observer the tokens use, enrolled in the same course.
- A fully seeded run of the integration tests has no skips for missing data. CI fails when one appears, by running pytest with a flag that turns those skips into failures.
- The second observee must not change what the existing observer tests expect. Tests that assume one observee are adjusted to look up the seeded student by id.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `integration-testing`: on the fully seeded instance, an integration test fails, rather than skips, when its seeded data is missing.
- `continuous-integration`: CI runs with the strict option, so missing seeded data fails the test instead of showing up as an unlisted skip.

## Impact

- Client: `scripts/seed/canvas_seed.rb`, `test/custom/conftest.py` (the strict seeded-data option), a shared seeded-data helper, the observer tests that assume one observee, and the CI workflow's pytest command.
- Depends on `add-client-ci-pipeline`, which moves the seed script into this repo and adds `--all`. The fork's local seed copy is not edited or committed.
- No change to the client package.
