# Design

## Context

See proposal.md for why. The audit, sweep and enforcement from `automate-api-docs-accuracy` are on the fork's `master`. They compare key names, JSON types, nulls and containers. The evidence rule keeps no response values, so no check can see an enum value. The documentation defines 58 response enums in 37 files; 17 of them are `workflow_state`.

Canvas defines values in three ways the code can read:

- `workflow do … state :x` blocks, in 83 models
- `validates :field, inclusion: …`, about 80 validators
- Rails `enum` declarations, which are rare

Many fields have no declaration. `Submission#submission_type` and `Assignment#submission_types` are set and compared with string literals across models, controllers and `lib/api/v1`. The API also renames some values: Course `created` and `claimed` are both returned as `unpublished`.

## Goals / Non-Goals

**Goals:**
- Both checks find all three known gaps without manual input.
- No mapping file: each documented enum finds its sources by itself.
- The static check needs no database and no Rails boot, like the rest of the lint.

**Non-Goals:**
- Request parameter enums (`@argument … "a"|"b"`). They only check what a client sends.
- Turning off strict enum checks in the generated client.
- Values no spec produces and no code names. The Home Assistant integration limits and reports those.

## Decisions

### D1. Record values only for enum fields

The recorder keeps a value only when the action's documented model gives the field `allowableValues`, and only when the value matches `\A[a-z][a-z0-9_]{0,63}\z`. Anything else is recorded as its type, as today. Enum values are fixed words from the code, not user data, so the evidence stays free of personal data and credentials.

- *Alternative: record every string value.* This would keep names, titles and tokens.

### D2. Find a documented enum's model by name

The documented model name is resolved to a Canvas model class with the same name, and its ancestors are included (`Assignment` < `AbstractAssignment`). It's done statically through the existing code index: the class name to its file, then its superclass chain. Documented models with no class are reported as unchecked, and don't fail.

### D3. Declared values first, mined values otherwise

For each documented enum on a matched model:

1. **Declared:** `workflow_state` takes its states from the model's `workflow` block. A field with an `inclusion:` validator takes its literal list, or the constant it names, resolved in the model's files. An `enum` gives its keys.
2. **Mined:** when nothing is declared, collect string literals assigned to the field or compared with it (`field = "x"`, `field: "x"`, `field == "x"`, `field != "x"`, `where(field: "x")`). Also collect string arrays in constants whose name contains the field name in capitals (`API_ALLOWED_SUBMISSION_TYPES`). Only these files count:
   - the model's own files
   - the `lib/api/v1` helpers and serializers the tracer reaches for actions returning that model
   - controllers that write the model

   Search the whole tree when that scoped set finds nothing.

- *Alternative: a mapping file from each enum to its source.* The user ruled this out: it's another file to keep in step.
- *Alternative: boot Rails and reflect.* Needs the database the lint avoids, and still misses undeclared fields.

### D4. Findings

| Kind | Raised when | Fails a check |
|---|---|---|
| `undocumented_value` | A response or the code holds a value the field's `allowableValues` lacks | Yes, unless listed |
| `unsourced_value` | A documented value appears in no response and no code | No, it's a note |
| `unchecked_enum` | The documented model matches no class | No, it's counted |

Each finding names the model, the field, the value and its source (`response`, `declared` or `mined`). The lint reports only findings the change introduces, compared with the base ref, as it does today.

### D5. A reason for values never returned

`lib/api_docs_audit/exceptions.yml` gains the reason `not_returned`: the code holds the value, but the API filters it out or renames it. Examples: Submission `deleted`, which the listing never returns, and Course `created` and `claimed`, which are returned as `unpublished`. A mined value from another field with the same name, such as the LTI scores controller's `submission_type`, is listed with `not_returned` as well.

### D6. The sweep only widens values

The codemod adds `undocumented_value` findings from responses and declared sources to `allowableValues` and to the description's list. Mined values go to the review list first, because a name collision can produce one. Values are never removed: an `unsourced_value` stays documented.

### D7. Client regeneration and seed coverage

The client is regenerated from the fork's `master` at a pinned commit SHA. Model tests parse each added value. The seed gains:
- a published "Not graded" assignment
- a discussion assignment the student has posted to
- a page assignment in a course with mastery paths, if the seeded instance allows it

The contract test then reaches these values. The seeded instance can enable mastery paths, but a page assignment makes the course's page listing fail in development: serializing its assignment loads a grading period group from a strict-loading `EnrollmentTerm`, which development raises on. Without the listing the contract test can't reach page show and revisions, so the seed leaves the page assignment out and only the model tests cover `wiki_page`. If `add-client-ci-pipeline` has moved the seed to `scripts/seed/`, the additions go there.

### D8. Number types from the schema and the code

A field documented as `integer` is reported as `integer_should_be_number` when either holds:

- **Column:** the documented model's table has a column of that name typed `float`, `decimal` or `numeric`. Canvas doesn't commit `db/structure.sql`, so column types come from `db/migrate`: `create_table`, `add_column`, `change_column`, `remove_column` and renames, oldest first, skipping `down`. Canvas squashes old migrations into `init_canvas_db.rb`, so the folder stays about 100 files and reading it takes well under a second. The lint reads each ref's migrations; the audit uses a schema dump when given `--structure`, and the migrations otherwise. On the current tree both give the same float columns.
- **Code:** the model's files, found as in D2, assign the field a value converted with `to_f`, as in `criterion[:points] = data[:points].to_f`. This covers serialized data such as rubric criteria, which have no column.

The model's table is its plural, its name as written (`rubric_criteria`), or the one table ending in it (`moderated_grading_provisional_grades`). A documented model with no table or class of its name, such as `ContentDetails`, is checked against every table with a column of that name, all of which must hold floats, and against `to_f` assignments anywhere under `app/models`. Those findings are `review` rather than `auto`, since the name may belong to something else.

The finding names its source (`column` or `code`) and where it was found, and the codemod widens it to `number` as it already does for response findings. A response that only ever held integers doesn't clear it. The lint also runs when `app/models` or `db/migrate` change.

- *Alternative: a committed schema dump.* Canvas doesn't keep one, and it would go stale between dumps.
- *Alternative: whole-number fixtures replaced by fractional ones.* Fixes the six known fields, but the next fixture with whole numbers hides the next field.

### D9. One model per name

The docs parser keeps one definition per `@model` name, so a second definition with different properties silently replaces the first. The audit and the lint report `duplicate_model` for a name defined in more than one file. It fails unless the definitions' properties match.

The sweep renames the definition whose controller isn't the model's main API, with a prefix naming that controller's resource, such as `CoursePaceModuleItem`, and updates its `"id"`, the `$ref`s, the `@returns` and the `[Name]` lists in that file. References in other files keep the main model. The lint treats a finding the base had under the old name as existing, so a rename doesn't surface old findings as new. Renames run first: a duplicate hides the other definition's fields from every check, and the second audit then reviews what it hid. The client is unpublished, so renamed classes need no compatibility layer. The 11 current duplicates go on the 3.2 review list with the proposed names; `RubricAssessment`'s two definitions match, so it isn't one.

- *Alternative: merge the definitions.* Hides real differences, such as course paces' `completion_requirement` being a plain object.

### D11. The generator reads plain enum lists

`lib/swagger_yard/canvas_adapter.rb` turns a property's `allowableValues` into an OpenAPI `enum`, but drops a property's plain `"enum"` (array `items.enum` already passes through). 38 documented lists, mostly LTI fields, are therefore plain strings in the client. The adapter reads `"enum"` the same way as `allowableValues`.

This narrows the client, so each list is checked before it's enforced. The audit already compared these lists with the code and responses, and the sweep added the missing values. Lists the audit could only check against responses, because no model class has the documented name, are checked by hand against their source constants, such as `Lti::ResourcePlacement` for placements. A list that can't be confirmed becomes a plain string with its values kept in the description. The check added two asset processor placements, a `disabled` deployment state, `jsonl` results and two discovery icons, and left three lists as plain strings: a tool's placement `message_type`, which its configuration sets; the page views service's `status`; and a course pace module's `context_type`, which isn't returned. The client is unpublished, so the stricter models break no one.

- *Alternative: a separate change.* It would need a second fork PR and a second client regeneration for the same problem.

### D10. Branches

| Repo | Branch | From |
|---|---|---|
| canvas-lms | `chore/api-docs-allowed-values` | `master` |
| canvas-lms-python-client | `fix/response-allowed-values` | `main` |

Nothing merges back without being asked.

## Risks / Trade-offs

- [Name collisions while mining] A field name shared by unrelated code produces false values. → Scoped files first (D3), mined values reviewed before the sweep (D6), and `not_returned` for those that remain.
- [Values built at runtime] A value built by interpolation or read from configuration has no literal. → The response check catches it if a spec produces it; otherwise it's out of scope.
- [Full audit time] Recording takes about 3.2 hours, so it runs by hand. → CI runs the static check in the lint, and API specs run the response check when `API_DOCS_CHECK` is set.
- [Upstream adds a value] A new state in an upstream merge changes a declaration. → The lint compares with the base ref and names the documented enum that's now out of date.
- [Recorded values] → Only enum fields, only values matching D1's pattern; the recorder specs check it.
- [`to_f` on an unrelated field with the same name] → Scoped to the model's files, and listed in the exceptions file if a false finding remains.
- [Enforcing plain enum lists] A list missing a value now breaks the client. → Lists checked only against responses are confirmed against the code first, or left unenforced (D11).
- [Renamed models change generated class names] → The client is unpublished; the regenerated diff in 4.1 shows each rename.

## Open Questions

- Whether the seeded instance can enable mastery paths for a page assignment. If not, `wiki_page` is covered by the static check and a model test only.
