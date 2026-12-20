# Design

## Context

See proposal.md. Integration tests call `require(...)` or `require_seeded(...)`, which skip with a reason when data is absent (`integration-testing`, "Integration tests skip when seeded data is absent"). `scripts/seed/canvas_seed.rb` on `ci/add-client-ci-pipeline` runs each step in `seed_all` through `all_step`, and must be safe to rerun (`seeded-canvas-instance`). The observer and student tokens belong to the oldest active `UserObservationLink`.

## Goals / Non-Goals

**Goals:**
- Every seeded precondition the integration tests name exists after `--all`.
- CI can't pass with a test skipped for missing seeded data.

**Non-Goals:**
- Changing what any test checks once its data exists.
- Seeding data for operations that no integration test covers yet.

## Decisions

### D1. Confirm before seeding more

The first task seeds a fresh instance with `--all` and runs the integration tests, so the list of real gaps comes from that run rather than from the partially seeded local instance. The proposal expects the appointment group, poll and to-do rows to pass then. If one doesn't, its seed step is fixed here.

Found on a fresh `--all` instance (51 passed, 6 skipped):

| Skipped test | Cause | Seed step |
|---|---|---|
| `test_observees_pagination` | one observee | second observee (D2) |
| `test_account_rubrics_typed` | no root account rubric | root account rubric (D2) |
| `test_account_calendars_pages_typed` | `account_calendar_visible` defaults to false, and the listing leaves hidden calendars out even for admins | account calendar (D2) |
| `test_appointment_groups_typed`, `test_appointment_group_participants_typed` | the group exists, but Canvas lists groups as manageable only through a course enrollment, never an account admin role | the admin also teaches the seeded course |
| `test_conversation_batches_typed` | Canvas lists only the caller's batches, and the batch belonged to the second admin | a batch for the first admin too |

The poll and to-do tests passed. The admin's teacher enrollment is newer than the course teacher's, so `ensure_role_tokens` keeps picking the same teacher.

### D2. Three new seed steps

Each step finds its record by a fixed title or key before creating it, as the existing steps do:
- **Root account rubric:** `account.rubrics` with title "Seeded Account Rubric" and one criterion.
- **Account calendar:** set `account_calendar_visible` on the root account. `Account` already lets an admin with `manage_account_calendar_visibility` see the calendar, so task 1.1 first confirms why the admin's listing is empty, and the step targets that cause.
- **Second observee:** create the student "Seeded Second Observee", enroll them in the seeded course, and link them to the token observer with `UserObservationLink.create_or_restore`. The link must be newer than the token pair's link, so `ensure_role_tokens` keeps picking the same student.

### D3. Strict mode turns skips into failures

`require` and `require_seeded` in `test_paginated_models.py`, and the inline skip in `test_observees.py`, skip by calling `pytest.skip`. They move to one helper in `test/custom/integration`. The other inline skips for missing seeded data (grading scheme, grading periods, discussion topic, course catalog) use it too. A new `--strict-seeded` option, registered in `test/custom/conftest.py`, makes that helper call `pytest.fail` with the same reason. CI passes it, and local runs against other instances don't. Skips for missing credentials (`CANVAS_ADMIN_API_TOKEN` and the others) stay skips, because the seed always provides them in CI. `scripts/ci/check_skips.py` still fails the job on those and on any other unlisted skip; `ci/expected-skips.txt` loses its six seed-gap entries and lists none.

### D4. Observer tests and two observees

The observee tests that read "the observee" look it up by the student id from the seed's environment (`CANVAS_STUDENT_ID`, if the seed writes it, or the student token's user), not by taking the first observee. Pagination tests use both observees.

## Risks / Trade-offs

- **[Risk]** A second observee changes what observer-scoped tests count, such as observee course listings. → D4 pins those tests to the seeded student, and the new student has no submissions.
- **[Risk]** Making the account calendar visible changes calendar responses for other tests. → Only the account calendar listing reads that flag. Calendar event tests filter by context.
- **[Open]** On a freshly seeded instance the course catalog tests can fail. `GET /api/v1/manually_created_courses_account`, which the contract test calls, saves the root account's whole `settings` from the web worker's in-memory copy. A worker that cached the account (for up to 60 seconds) before the seed set `enable_course_catalog` erases that setting. Seen once, with the tests starting 40 seconds after the setting was written. The seed isn't missing data, so no seed step fixes it; restarting `web` after seeding would. Not part of this change.
