# Design

## Context

See proposal.md for why. What the code and the evidence show, at fork `master` `476facd`:

- **Responses.** `Api::V1::QuizQuestion#question_json` returns `question_data["answers"]` as stored. `Quizzes::QuizQuestion::AnswerParsers` builds the stored answers, and each parser writes its own keys:

  | question type | keys besides `id`, `text`, `comments`, `comments_html`, `weight` |
  |---|---|
  | multiple choice, multiple answers | `html` |
  | true/false, short answer, missing word | none |
  | fill in multiple blanks, multiple dropdowns | `blank_id`, a string |
  | matching | `left`, `right`, `match_id`, and `left_html` and `html` when sent; no `weight` |
  | numerical | `numerical_answer_type`, then `exact` and `margin`, `approximate` and `precision`, or `start` and `end`; all floats except `precision` |
  | calculated | `weight`, `variables` (a list of `name` and `value`) and `answer`, a float; no `text` or comments |
  | essay, file upload | whatever the caller sent, since these store answers unparsed |

- **Students** see only `id`, `text`, `html`, `blank_id` and `variables`.
- **Recorded spec responses** hold `text` and `weight` in most answers, `answer_text` in a few, `html` as null and `blank_id` as a string.
- **Requests.** The parsers read `answer_text` or `text`, and default to an empty string, so neither is required when writing either. `Answer` is the documented type of `question[answers]`, but the generator turns `[[Answer]]` into a plain string, so no request model uses `Answer`.
- **The audit.** `DocsParser::Definition` keeps a model's `properties` and drops its `required` list. 30 `@model` definitions have one.
- **Reach.** Comparing the CI contract probes for all four roles with the spec, 36 required fields were reached in a response. Only these two were missing.

## Goals / Non-Goals

**Goals:**
- `Answer` describes every answer Canvas returns, for every question type and role.
- A required field that Canvas leaves out fails a check in the fork, before it reaches the client.

**Non-Goals:**
- Typing `question[answers]` in request bodies. The generator has to support a list of a model as an argument type, which is closer to `nest-array-body-parameters`. That change doesn't cover it today. The request-only names the docs get wrong, such as `exact` for `answer_exact` and `answer_comments` for `answer_comment`, belong with it.
- Inferring `required` from responses. A field seen in every recorded response still isn't proven to be always there.
- Typing `matches`, `variables` and `formulas` on `QuizQuestion`. They're documented without a type, so they parse.

## Decisions

### D1. One `Answer` model with nothing required

Remove `required` from `Answer`. No key is in every answer: matching answers have no `weight`, calculated answers have no `text`, and students never get `weight`. `answer_text`, `answer_weight` and the other `answer_*` fields stay documented, with descriptions saying they are the names used when writing an answer, and that Canvas returns them only for question types whose answers it stores as sent. The response names get descriptions too.

*Alternative:* split it into a response model and a request model. Rejected for now. No generated request uses the model, so the request half would be an unused class, and the response half would still need the `answer_*` fields for essay questions. It can be split when `question[answers]` is typed.

*Alternative:* require `text` and `weight` in place of the old names. Rejected, because matching, calculated and student responses would fail.

### D2. Types follow the parsers

- `blank_id` becomes `string`. The parsers store the blank's name, and the recorded response agrees.
- `end` becomes `number`, like `start`. Both are set with `to_f`, so `10.0` fails today.
- Added: `left`, `right` and `left_html` (string), `match_id` (integer), `answer` (number), and `variables` (a list of objects with `name` and `value`). A variable's `value` is a formatted string, or a float when the variable has no declared scale, so it is documented as both.
- `id` needs a check. Several parsers keep the `id` as sent, so a form-encoded write, as Canvas's own quiz editor sends, may store it as a string. If a spec shows one returned, it is documented as `["integer", "string"]`. If not, it stays `integer`.
  **Settled:** a form-encoded update returns a string `id` for multiple answers, numerical, matching and essay questions, so it is `["integer", "string"]`.
- `answer_weight` becomes `["integer", "string"]`. Essay answers are stored as sent, so a form-encoded write returns `"100"`. Found while settling `id`.

In the client, both are generated as union wrappers (`AnswerId`, `AnswerAnswerWeight`), whose value is `actual_instance`.

### D3. `missing_required` comes from responses

`DocsParser` keeps each model's `required` list. For each recorded response, `Comparison` finds every object it resolves to a documented model, and reports each required field whose key isn't recorded for that object. The finding names the action, model, field and roles, and its `apply` is `review`. The sweep doesn't change `required` by itself.

- **One response is enough.** A missing optional field says nothing, so documented fields that are never seen stay an audit-only note. A required field is a promise about every response, and the client rejects the first one that breaks it. So the response check can report it too.
- **Objects with no recorded keys are skipped**, such as an empty list's items or a null reference.
- **Responses with string ids count.** They change types, not which keys exist.
- **Keys of a list's items are recorded together**, so a key missing from only some items isn't seen. The spec examples in D4 cover that for `Answer`.

*Alternative:* have the lint check `required` against the traced code. Rejected, because answers are stored JSON that the tracer can't follow, and it would have missed this bug.

*Alternative:* drop `required` from every response model. Rejected, because 34 of the 36 reached fields are right, and it would make every `id` optional in the client.

### D4. Specs cover every question type

`quiz_questions_api_spec.rb` gets one example for each question type, created through `question_data` so the real parsers run, then read through `raw_api_call`. With `API_DOCS_CHECK=1`, these fail on any key or type the docs lack. One more example reads a submission's questions as a student, for the cut-down answers.

### D5. The client fixture comes from Canvas

The fixture is the teacher's `GET .../questions` response for a quiz holding one question of each type, captured from a disposable instance (`docs/ci/pipeline.md` in `add-client-ci-pipeline`, or the local seeded one). The contract test alone isn't enough, because the seed only has a multiple choice question.

## Risks / Trade-offs

- **[Risk]** `missing_required` turns up more findings in the recorded spec responses, which cover more actions than the probes. → That's what it's for. Each is fixed in the docs, or listed with a reason when a spec's stubbed data caused it.
- **[Trade-off]** Every `Answer` field is optional, so callers must handle `None`. → That matches what Canvas returns, and the descriptions name the question types each field belongs to.
- **[Trade-off]** `quiz_question.answers[0].answer_text` is now usually `None` instead of a parse error. → The description points to `text`.

## Migration Plan

1. Fork PR into `master`: the check (D3), then the docs and specs (D1, D2, D4).
2. Client PR into `main`, regenerated from the merged fork commit.
3. `generation.lock.yaml` moves to that commit. If `add-client-ci-pipeline` (client PR #6) has merged by then, the client PR changes it. If not, PR #6 merges `main` and moves it, as it did for `476facd`.

Rollback: revert the client PR, then the fork PR. The lock file goes back with the client.
