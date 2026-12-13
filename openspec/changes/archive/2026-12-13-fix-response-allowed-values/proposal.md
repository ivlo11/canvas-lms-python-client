# Proposal

## Why

The generated client checks every documented response enum strictly: a value outside a field's `allowableValues` raises a validation error, and the whole page of results fails to parse. Canvas sends values the documentation leaves out. Checked in the Canvas source:

- a submission's `submission_type` can be `discussion_topic`, `basic_lti_launch` or `peer_review`
- an assignment's `submission_types` can include `wiki_page`, `attendance`, `magic_marker`, `ams` or `default_external_tool`
- an assignment's `grading_type` can be `not_graded`

Number types have the same problem. The client rejects a float in a field documented as `integer`, and six such fields hold floats:

| Field | Why it's a float |
|---|---|
| `RubricCriteria.points` | `rubric.rb` converts criterion points with `to_f` |
| `RubricCriterion.points` | same |
| `RubricAssessment.score` | `double precision` column |
| `ProvisionalGrade.score` | `double precision` column |
| `ContentDetails.points_possible` | `double precision` column |
| `CompletionRequirement.min_score` | `context_module.rb` converts it with `to_f` |

The Canvas Home Assistant integration now lists every submission of a student. One turned-in discussion or one "Not graded" assignment fails its whole refresh, and so does a rubric criterion worth `3.0` points, which a consumer hit when updating to the "Not graded" fix. The seeded instance has none of these values, so the contract test passes. None of the existing documentation checks compares values, so nothing stops the next gap.

The audit's `integer_should_be_number` check missed all six number fields:
- Spec fixtures only use whole-number rubric points, so every recorded response held integers.
- Two controllers each define a model named `ModuleItem`. The parser keeps the course paces version, whose `completion_requirement` is a plain object, so the audit never reaches `min_score` or `points_possible`, even though responses held floats for both. Ten more model names are defined twice with different properties.

## What Changes

- Audit all 58 documented response enums against two sources:
  - **responses:** values seen in spec responses and GET probes
  - **code:** values Canvas declares or uses for the field
- Fix the gaps in the controller documentation (`allowableValues` and the field description) across all APIs in one pass. Values the API never returns are listed in the exceptions file with a reason.
- Add two checks in the canvas-lms fork that keep the values right:
  - **Response check:** with `API_DOCS_CHECK` set, an API spec fails when a response holds a value its field's `allowableValues` doesn't list.
  - **Static check:** `script/api_docs_lint` compares each documented enum with the values in the code, with no mapping file. It matches the documented model to its Canvas model by name. It reads declared values first (`workflow` states, `inclusion:` validators, Rails `enum`), and otherwise collects the string literals the code assigns to or compares with the field.
- Fix number types:
  - Change the six fields above from `integer` to `number`.
  - The audit and the lint report a field documented as `integer` when its column is `double precision` or `numeric`, or when the model sets it with `to_f`. This doesn't depend on what spec fixtures happen to hold.
  - The audit and the lint report a model name defined more than once. Duplicates whose properties differ are renamed, so each `$ref` resolves to the model its controller means.
- Enforce plain `"enum"` lists in the client. The spec generator turns `allowableValues` into an OpenAPI `enum` but drops a property's plain `"enum"`, so 38 documented lists, mostly LTI fields, never reach the client. The generator reads both. Each list was checked against the code first: 35 are enforced, some with missing values added, and 3 that Canvas can't bound stay plain strings. The client is unpublished, so the stricter models break no one.
- Record values in audit evidence for documented enum fields only, and only when a value looks like an enum value.
- Add an exceptions reason, `not_returned`, for values the code holds but the API never sends, such as a deleted submission's state or a course state the API renames.
- Regenerate the client from the fork's `master` and extend the seed so the contract test reaches a "Not graded" assignment and a turned-in discussion.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `api-docs-audit`: evidence may hold values of documented enum fields. The audit reports enum values the documentation lacks, integer fields that hold floats, and model names defined more than once.
- `api-docs-enforcement`: spec responses and the code are checked against each enum's documented values, and the exceptions file gains a reason for values never returned.
- `api-docs-sweep`: documented values are widened to cover what Canvas returns, and never narrowed. Integer fields that hold floats become `number`, and duplicate model names are made unique.

## Impact

- **canvas-lms fork:** branch `chore/api-docs-allowed-values` from `master`.
  - `lib/api_docs_audit/`: value evidence, the static value source, the comparison and the new reason.
  - `spec/support/api_response_recorder.rb` and the response check.
  - `script/api_docs_lint`.
  - Controller documentation, `lib/api_docs_audit/exceptions.yml`, and `doc/api_docs_audit/enforcement.md`.
  - The seed script and the regenerated spec stay uncommitted.
- **canvas-lms-python-client:** branch `fix/response-allowed-values` from `fix/add-returns-for-paginated-models`.
  - Regenerated models, generated from a pinned `master` commit SHA.
  - Model tests for the added values and for float points and scores, and seed additions for the contract test.
- **Canvas Home Assistant integration:** updates its client pin once this lands. Reporting and limiting failures that slip past these checks is planned separately in that repo.
