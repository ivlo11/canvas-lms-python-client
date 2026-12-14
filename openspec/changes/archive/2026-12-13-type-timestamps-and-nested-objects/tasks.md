# Tasks

Never commit `spec/manual_seeding/large_gradebook_seeds.rb` or `public/doc/openapi/canvas.openapi.yaml`, and never stash them when switching branches. Tokens appear only in reports to the user. Commit only to the branch named in each section, and push or open a PR only when asked.

## 1. Timestamps (canvas-lms, `chore/api-docs-typed-fields` from `master`)

- [x] 1.1 Map `datetime`, `timestamp` and `date` columns to their own types in `ColumnTypes` (D1); verify `submissions.cached_due_date` reads as `datetime`, and the existing number checks are unchanged
- [x] 1.2 Report `string_should_be_datetime` from columns in the audit and in `script/api_docs_lint`, against the base ref; verify documenting `cached_due_date` as `string` on a scratch branch makes the lint fail, and that an unchanged field reports nothing
- [x] 1.3 Mark ISO 8601 strings as `string:timestamp` in the recorder and report the finding from responses (D1); verify the scenarios for a timestamp, mixed strings and fewer than two responses

## 2. Nested objects (canvas-lms)

- [x] 2.1 Record nested keys and types one level down (D2); verify a course listing's record holds `teachers` and `enrollments` keys and no values
- [x] 2.2 Report `untyped_object` when a model holds every recorded key, listing candidates when several do (D3); verify `Course.teachers` lists `UserDisplay` among its candidates, and that empty and fewer-than-three-key cases report nothing
- [x] 2.3 Document `CourseEnrollment` and refer `Course.enrollments` to it (D4), and describe when `Course.html_url` is returned (D5); verify the enum check reports nothing for `CourseEnrollment.type`

## 3. Sweep (canvas-lms)

- [x] 3.1 Add `set_type` and `set_ref` to the codemod, and a `--choices` file for ambiguous matches to the sweep, with specs (D3, D6)
- [x] 3.2 Run the audit on recorded responses from the full spec suite, list the findings for review, and apply the accepted ones; list rejected ones in `exceptions.yml` with a reason
- [x] 3.3 Run the audit and the lint, `rspec spec/lib/api_docs_audit`, and `bin/rails doc:api`; verify no unlisted `string_should_be_datetime` or `untyped_object` remains, and that the regenerated spec's diff only changes string formats and `$ref`s
- [x] 3.4 Update `doc/api_docs_audit/enforcement.md`, and commit in fork format

## 4. Client (canvas-lms-python-client, `fix/typed-timestamps-and-objects` from `main`)

- [x] 4.1 Once section 3 is merged, regenerate from fork `master` at its commit SHA; verify the model diff only changes timestamp fields to `datetime` or `date`, types matched objects, and adds `CourseEnrollment`
  **Notes:** regenerated from `bf3d7d8ff3e4879e1b702999287838fdf1a2db44` with the `openapitools/openapi-generator-cli:latest` image, now 7.29.0-SNAPSHOT. 102 fields became `datetime` and 4 `date`, 57 untyped objects became models, and `CourseEnrollment` is new. The fork also added 7 returned fields to `ContentDetails` and `RubricCriterion`, and typed `EstimatedDuration.duration` as an integer. The generator update makes `aiohttp_retry` a lazy import and honors `assert_hostname` in `rest.py`. The manifest is the sorted union of the old and new lists.
- [x] 4.2 Add model tests that parse a captured course listing and submissions; verify teachers are `UserDisplay`, enrollments are `CourseEnrollment` with `type` `student`, and `cached_due_date` is an aware datetime, and that they fail on the previous models
  **Notes:** `test_typed_fields.py` parses a student course listing captured with `include[]=teachers` and the observee submissions. On the previous models, 52 of its 55 cases fail. The discussion entry tests now expect `UserDisplay` and `File`.
- [x] 4.3 Run the unit, integration and GET contract tests as all four roles; verify no parse failures, and report the operations they couldn't reach
  **Notes:** the three `feature_flags_index*` operations fail as admin on `state` value `hidden`, which the fork's `FeatureFlag.state` enum leaves out. The previous models fail them the same way, with the same admin counts. No other operation fails to parse. Two integration tests still read a discussion attachment as a dict and `grades` on course enrollments, which a course listing never returns; both are updated.
- [x] 4.4 Commit on `fix/typed-timestamps-and-objects`; verify the commit holds the regenerated client, the tests and the generation source SHA

## Workflow follow-up

- Open the fork PR into `master` and the client PR into `main` when asked. Done: fork PR #8 (merged) and client PR #7.
- Propose a Home Assistant change that drops `_parse_due` and `teacher_names`, reads the typed fields, and pins the new client. Done: `adopt-typed-client` in canvas-lms-homeassistant.
- Sync the delta specs and archive the change after review. Done in client PR #7.
