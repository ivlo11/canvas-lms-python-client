# Proposal

## Why

The client can't read quiz questions. `quiz_questions_index` and `quiz_questions_show` fail as teacher in the GET contract test, because the fork documents `Answer.answer_text` and `Answer.answer_weight` as required and Canvas returns the same data as `text` and `weight`. These are the last two contract failures, so they keep the `integration` job in `add-client-ci-pipeline` red and hold up `v0.1.0`.

No check caught it. The audit and the response check compare types, nulls, values and undocumented fields, but never read a model's `required` list.

## What Changes

**Fork (canvas-lms, on a branch from `master`):**
- The audit and the response check report `missing_required`: a field documented as required that a successful response leaves out.
- `Answer` has no required fields. `answer_text` and `answer_weight` stay documented as optional, since some question types return answers as they were sent.
- `Answer` matches what Canvas stores for each question type: `blank_id` is a string, `end` is a number, and the missing keys for matching and formula questions are added (`left`, `right`, `left_html`, `match_id`, `answer`, `variables`).
- Any other `missing_required` finding is fixed in the docs or listed with a reason.

**Client (canvas-lms-python-client, on a branch from `main`):**
- Regenerated from fork `master` at a pinned commit. `Answer` parses the answers of every question type.
- A model test parses a question of each type that returns answers.
- The GET contract test has no parse failures for any role.

**Not in this change:** sending answers. `question[answers]` is generated as a plain string in the create and update requests, so the client can't send a list of answers. That needs a generator change; see design.md.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `api-docs-audit`: the audit reports required fields that responses leave out.
- `api-docs-enforcement`: the response check fails on a required field a response leaves out.
- `api-docs-sweep`: the contract check covers quiz questions as teacher.

## Impact

- Fork:
  - `lib/api_docs_audit/docs_parser.rb`, `lib/api_docs_audit/comparison.rb` and their specs
  - `spec/support/api_docs_check.rb`, `doc/api_docs_audit/enforcement.md`
  - `app/controllers/quizzes/quiz_questions_controller.rb`, `spec/apis/v1/quizzes/quiz_questions_api_spec.rb`
  - `lib/api_docs_audit/exceptions.yml` and other controller docs, only if the new finding turns up more
- Client: `Answer`, its docs and generated test, a new fixture and model test, and `generation.lock.yaml`.
- `add-client-ci-pipeline`: task 4.4 can be ticked once its lock file moves to the new fork commit.
