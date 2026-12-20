# Tasks

Never commit `spec/manual_seeding/large_gradebook_seeds.rb` or `public/doc/openapi/canvas.openapi.yaml`, and never stash them when switching branches. Tokens appear only in reports to the user. Commit only to the branch named in each section, and push or open a PR only when asked. Run Ruby in the `canvas-lms-web-1` container.

## 1. Required-field check (canvas-lms, `fix/quiz-answer-docs` from `master`)

- [x] 1.1 Keep each model's `required` list in `DocsParser` (D3), with a spec for a `@model` comment and a `lib/schemas/docs` schema; verify `Answer` gives `answer_text` and `answer_weight`, and a model with no list gives none
- [x] 1.2 Report `missing_required` in `Comparison` (D3), with specs for a top-level object, list items, a nested model, an optional field, an empty list and a string-id response; verify the audit on the recorded evidence reports `Answer.answer_text` and `Answer.answer_weight`
- [x] 1.3 Add `missing_required` to the response check's kinds and correct its header comment, with a spec; verify `API_DOCS_CHECK=1 bin/rspec spec/apis/v1/quizzes/quiz_questions_api_spec.rb` fails naming both fields
- [x] 1.4 Describe `missing_required` in `doc/api_docs_audit/enforcement.md`, including why one response is enough; verify `bin/rspec spec/lib/api_docs_audit` passes, then commit the check in fork format

## 2. Answer docs (canvas-lms, same branch)

- [x] 2.1 Add examples to `quiz_questions_api_spec.rb` that read a question of each type in design.md's table, and a submission's questions as a student (D4); verify they pass without the check, and with `API_DOCS_CHECK=1` fail on the keys and types D2 lists
- [x] 2.2 Settle `Answer.id` (D2): update a multiple answers question with a form-encoded body that holds string ids, and read it back; record in the commit whether a string id is returned
- [x] 2.3 Fix `@model Answer` (D1, D2): no `required`, corrected and added fields, and descriptions that tell the written names from the returned ones; verify the examples from 2.1 pass with `API_DOCS_CHECK=1`, and `script/api_docs_lint --base origin/master` and the `Lint/ApiDocs` cop pass
- [x] 2.4 Fix every other `missing_required` finding in the docs, or list it with a reason; verify `script/api_docs_audit`, on the recorded evidence plus a fresh recording of `spec/apis/v1/quizzes`, exits zero with no unlisted findings or stale entries
- [x] 2.5 Run `bin/rake doc:openapi`; verify the spec diff changes only `Answer` and what 2.4 accounts for, then commit the docs in fork format

## 3. Client (canvas-lms-python-client, `fix/quiz-answer-docs` from `main`)

- [x] 3.1 Once sections 1 and 2 are merged, regenerate from fork `master` at its commit SHA with the generator digest pinned in `generation.lock.yaml`; verify the model diff holds only the changes from 2.3 and 2.4
- [x] 3.2 Capture the listing of a quiz with one question of each type as a fixture (D5), and add a model test that parses it and checks the type-specific values; verify it fails on the previous models
- [x] 3.3 Run the unit, integration and GET contract tests as all four roles; verify no parse failures, including `quiz_questions_index` and `quiz_questions_show` as teacher
- [x] 3.4 Move `generation.lock.yaml` to the new fork commit if it is on `main` by then (Migration Plan step 3), and verify `scripts/ci/check_drift.sh` passes; otherwise note the SHA here for client PR #6 **Note:** `generation.lock.yaml` is not on `main` yet. Client PR #6 moves `canvas_lms.ref` to `7463239291f7f3463cd161712945624764dc28a3` after merging `main`, with the same generator digest.
- [x] 3.5 Commit on `fix/quiz-answer-docs` with this change's artifacts; verify the commit holds the regenerated client, the fixture, the test and the generation source SHA

## Workflow follow-up

- Done: fork PR #10 merged into `master` (`7463239`), and client PR #9 into `main` (`a91b62e`).
- Still open, on client PR #6: merge `main` and move the lock (3.4). Once the lock file holds the new commit and `integration` passes on client PR #6, tick task 4.4 of `add-client-ci-pipeline`.
- Done: delta specs synced and the change archived.
