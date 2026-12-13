# Tasks

Never commit `spec/manual_seeding/large_gradebook_seeds.rb` or `public/doc/openapi/canvas.openapi.yaml`, and never stash them when switching branches. Tokens appear only in reports to the user. Commit only to the branch named in each section. Don't merge back or open a PR unless asked.

## 1. Value evidence and response check (canvas-lms, `chore/api-docs-allowed-values` from `master`)

- [x] 1.1 Make the recorder keep values of fields documented with allowed values, only when they match D1's pattern; verify recorder specs for an enum value, free text in an enum field, and a token in a non-enum field
- [x] 1.2 Extend the response check to raise `undocumented_value` for a value missing from a field's allowed values; verify `spec/apis/api_docs_check_spec.rb` cases for an undocumented value, a documented value, and the check disabled
- [x] 1.3 Add the `not_returned` reason to the exceptions loader; verify specs that an entry with it covers a matching finding and an entry with an unknown reason still fails

## 2. Static value source (canvas-lms, `chore/api-docs-allowed-values`)

- [x] 2.1 Resolve a documented model to its Canvas model class and ancestors through the code index (D2); verify specs for `Assignment` to `AbstractAssignment`, a model with no class (unchecked), and a namespaced model
- [x] 2.2 Read declared values from `workflow` blocks, `inclusion:` validators with a literal or a constant, and `enum` declarations (D3); verify specs that `grading_type` yields `not_graded` and Submission `workflow_state` yields `deleted`
- [x] 2.3 Mine string literals and capitalised-name constant arrays for undeclared fields, scoped as D3 describes; verify specs that `submission_type` yields `discussion_topic`, `basic_lti_launch` and `peer_review`, and that `submission_types` yields `wiki_page` and `ams`
- [x] 2.4 Compare the values with each documented enum in `script/api_docs_lint`, reporting only what the change introduces against the base ref (D4); verify that adding a value to `ALLOWED_GRADING_TYPES` on a scratch branch makes the lint fail and name `Assignment.grading_type`, and that a change touching no enum source reports none
- [x] 2.5 Measure the lint's run time on a branch touching `lib/api/v1/assignment.rb` and report it; verify it stays within the pre-commit hook's existing budget or report the difference

- [x] 2.6 Report `integer_should_be_number` from column types and from `to_f` assignments in the model's files (D8), in the audit and the lint; verify specs for a `double precision` column, a serialized field set with `to_f`, and an integer column that isn't reported, and that the real tree reports all six fields in the proposal
- [x] 2.7 Report `duplicate_model` for a model name defined in more than one file with different properties (D9), in the audit and the lint; verify specs for differing and identical duplicates, and that the real tree reports `ModuleItem`

## 3. Audit and sweep (canvas-lms, `chore/api-docs-allowed-values`)

- [x] 3.1 Record spec responses on `canvas_test` and run the full audit; verify all three known gaps and the six number fields are reported, and report every `undocumented_value`, `unchecked_enum`, `integer_should_be_number` and `duplicate_model` count by source
- [x] 3.2 Give the user the review list: mined values, any value that looks like a collision, and the proposed name for each duplicate model. **Stop until the user has decided.**
- [x] 3.3 Extend the codemod to add values to `allowableValues` and the description's list, never removing any (D6); verify codemod specs for both, and for layout being preserved
- [x] 3.4 Apply the sweep and the review decisions: added values, number types and model renames. List the rest in `exceptions.yml` with reasons; verify a second audit leaves no unlisted `undocumented_value`, `integer_should_be_number` or `duplicate_model`
- [x] 3.5 Run `bin/rails doc:api` and the `spec/apis/swagger` specs, regenerate the spec (not committed), and verify its diff only adds enum values, widens the number types and renames the duplicate models
- [x] 3.6 Check `doc/api_docs_audit/enforcement.md` against what was built and correct it; verify every command it shows runs as described
- [x] 3.7 Commit the tooling and the controller docs as separate commits in the fork's format; verify with `git log --stat` that neither includes the seed script or the spec
- [x] 3.8 Make the spec generator read a property's `"enum"` as it reads `allowableValues` (D11); verify adapter specs for a plain enum, an `allowableValues` list, and both on one property
- [x] 3.9 Check each plain enum list the audit could only check against responses, and those with values the recorder can't capture, against its source in the code; add missing values, and turn a list that can't be confirmed into a plain string with its values in the description; verify the audit and the lint still pass
- [x] 3.10 Regenerate the spec (not committed) and commit 3.8–3.9 in the fork's format; verify the spec diff only adds `enum` to plain-enum fields

## 4. Regenerate and verify (client, `fix/response-allowed-values` from `main`)

- [x] 4.1 Regenerate the client from the fork's `master` at a pinned commit SHA once section 3 is merged there; verify the model diff only widens enum checks, adds the plain-enum checks, changes the number fields to float and renames the duplicate models
- [x] 4.2 Add model tests parsing each added value, including a turned-in discussion submission, a "Not graded" assignment and a rubric criterion worth `3.0` points; verify they fail on the previous models and pass on the new ones
- [x] 4.3 Extend the seed with a "Not graded" assignment, a discussion the student has posted to, and a page assignment if mastery paths can be enabled (D7); verify the contract test reaches each as observer and student with no validation error
- [x] 4.4 Run the unit tests, the contract test and the integration tests; verify all pass and report the operations the contract test couldn't reach
- [x] 4.5 Commit on `fix/response-allowed-values`; verify the commit holds the regenerated client, the tests and the generation source SHA

## Workflow follow-up

- Update the Canvas Home Assistant integration's client pin after the client branch lands.
- Sync the delta specs and archive the change after review.
