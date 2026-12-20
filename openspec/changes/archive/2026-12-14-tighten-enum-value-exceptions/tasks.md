# Tasks

Never commit `spec/manual_seeding/large_gradebook_seeds.rb` or `public/doc/openapi/canvas.openapi.yaml`, and never stash them when switching branches. Tokens appear only in reports to the user. Commit only to the branch named in each section, and push or open a PR only when asked. Run Ruby in the `canvas-lms-web-1` container.

## 1. Value checks (canvas-lms, `chore/api-docs-value-exceptions` from `master`)

- [x] 1.1 Make `Exceptions` reject an `undocumented_value` entry without `observed` (D1), with a spec; verify loading an entry with only model and field fails and names it
- [x] 1.2 Report values only the tree-wide fallback finds as `unscoped_value` and add it to `NOTE_KINDS` (D2), with a spec; verify `FeatureFlag.state` no longer reports `graded` or `invited` as `undocumented_value`, and that the audit counts them as notes
- [x] 1.3 Resolve constant references and arrays of constants in the code search, and bring in a referenced class's field-named constants (D3), with specs; verify `FeatureFlag.state` reports `hidden` and `disabled` from `Feature::VALID_STATES` as scoped findings
- [x] 1.4 Report `contradicted_exception` in `script/api_docs_audit` for a `not_returned` entry a recorded response contradicts (D4), with a spec; verify an entry for `FeatureFlag.state` `hidden` against the recorded admin evidence is reported and the audit exits non-zero
- [x] 1.5 Replace the ten field-wide `undocumented_value` entries with one entry for each value the scoped search still reports; verify `script/api_docs_lint --base origin/master` passes and the audit reports no stale or contradicted entries for those fields
- [x] 1.6 Update `doc/api_docs_audit/enforcement.md`: value entries name the value, `unscoped_value` notes are read during a sweep, and responses overrule `not_returned`; verify `bin/rspec spec/lib/api_docs_audit` passes

## 2. Docs and a clean audit (canvas-lms)

- [x] 2.1 Document `hidden` in `FeatureFlag.state`'s allowed values and description, saying only site admins see it; verify the lint and the audit report nothing for `hidden`
- [x] 2.2 Check whether the feature flag API can return `disabled`, from `lib/feature.rb`, `FeatureFlags::Loader` and the recorded evidence (D6); document it or list it by value with `not_returned`, and record the reasoning in the commit
- [x] 2.3 Review any other scoped `undocumented_value` findings that 1.3 surfaces, and fix each in the docs or list it by value with a reason
- [x] 2.4 Review the 120 `unseen_field` findings and `ReportParameters.enrollment_term_id`'s `type_conflict` with `script/api_docs_sweep --review` (D7); verify `script/api_docs_audit` on the recorded evidence exits zero with no unlisted findings, contradicted exceptions or stale entries
- [x] 2.5 Run `bin/rake doc:openapi`; verify the spec diff adds `hidden` to `FeatureFlag.state` and changes nothing else that 2.2 and 2.3 don't account for. Then commit the tooling and the docs separately, in fork format

## 3. Client (canvas-lms-python-client, `fix/feature-flag-hidden-state` from `main`)

- [x] 3.1 Once section 2 is merged and `type-timestamps-and-nested-objects` is merged into `main`, regenerate from fork `master` at its commit SHA; verify the model diff adds `hidden` to `FeatureFlag.state` and holds only the changes 2.2 and 2.3 made
  **Notes:** regenerated from `476facdbee2440199bfe788b970f7081287e9047` (fork PR #9, rebased onto `master`) with the local `openapitools/openapi-generator-cli:latest` image, still 7.29.0-SNAPSHOT. The model diff adds `hidden` to `FeatureFlag.state` and `course_template_copy` to `ContentExport.export_type` (2.3), and makes `ReportParameters.enrollment_term_id` an integer-or-string `ReportParametersEnrollmentTermId` (the `type_conflict` fix from 2.4). The manifest is the sorted union of the old and new lists.
- [x] 3.2 Capture an admin account feature flag listing that holds a `hidden` feature as a fixture, and add a model test that parses it; verify the test fails on the previous models
  **Notes:** the seeded `CANVAS_ADMIN_API_TOKEN` user is an account admin, not a site admin, so it never sees hidden features. The fixture was captured as the instance's site admin (user 1) with a local dev token, and cut to three hidden features and one in each other state. `test_hidden_feature_flags.py` also checks a string `enrollment_term_id`, and `test_allowed_values.py` adds `course_template_copy`. 6 cases fail on the previous models.
- [x] 3.3 Run the unit, integration and GET contract tests as all four roles; verify no parse failures, including the three `feature_flags_index*` operations as admin, and report the operations they couldn't reach
  **Notes:** unit 4238 passed, 193 skipped; integration 47 passed, 10 skipped; no parse failures for any role. Parsed / HTTP error / skipped: admin 314/71/145, teacher 273/105/152, observer 163/141/226, student 210/138/182. Skips are mostly `no_data` (no seeded record to name), plus 22 downloads, 13 session-only and 7–8 with unfillable required parameters. A second admin pass with the site admin token parsed 320 operations, including the three `feature_flags_index*` listings with hidden features; `feature_flags_show*` are skipped for want of a feature name.
- [x] 3.4 Commit on `fix/feature-flag-hidden-state` with this change's artifacts; verify the commit holds the regenerated client, the tests and the generation source SHA

## Workflow follow-up

- Open the fork PR into `master` and the client PR into `main` when asked. Done: fork PR #9 (merged) and client PR #8.
- After the client PR merges, apply the Home Assistant change `adopt-typed-client` in canvas-lms-homeassistant, pinning the client merge commit.
- Sync the delta specs and archive the change after review. Done in client PR #8.
