# Design

## Context

The audit, lint and sweep in `lib/api_docs_audit/` already handle enum values and number types (`fix-response-allowed-values`). This change adds two more kinds of finding and reuses that machinery:

- `ColumnTypes` reads column types from `db/migrate` with no database, and maps `datetime`, `timestamp` and `date` columns to `string` today.
- Evidence records hold every key path in a response and its JSON types (`"fields": {"[].id": ["integer"], "[].teachers[].id": ["integer"], ...}`), down to eight levels, with `[]` for list items. Keys inside objects are already there.
- The codemod edits `@model` JSON in controller comments, and the sweep applies reviewed findings and skips listed exceptions.
- The OpenAPI adapter maps `datetime` to `string` with `format: date-time`, and `date` to `format: date`. The generator turns those into `datetime` and `date`.

Checked against the seeded Canvas:
- `cached_due_date` is `2026-10-18T14:19:41Z`.
- `teachers` entries hold `id`, `anonymous_id`, `display_name`, `avatar_image_url`, `html_url` and `pronouns`.
- Course enrollments hold `type: "student"`, the role, state and score fields, which come from `default_enrollment_attributes` and `total_scores` in `lib/api/v1/course_json.rb`.
- `html_url` is absent from `GET /users/:id/courses`.

## Goals / Non-Goals

**Goals:**
- Find timestamps documented as `string`, and untyped objects that match a model, across every API, and fix them in the controller docs.
- Fix the three fields the Home Assistant integration works around, and say when `Course.html_url` is returned.
- Regenerate the client with these types.

**Non-Goals:**
- Typing objects that match no model, or more than one. They stay untyped.
- A general check that a `$ref` matches the shape each endpoint returns. `CourseEnrollment` is fixed by hand. A general check could follow once nested keys are recorded.
- Changing the Home Assistant integration. That's its own change after the client lands.

## Decisions

### D1. Timestamps from columns first, responses second

A field documented as `string` is a timestamp when the documented model's table has a `datetime` or `timestamp` column of that name, which gives `datetime`, or a `date` column, which gives `date`. Column types come from `ColumnTypes`, which stops mapping these columns to `string`. That needs no responses, so the lint can use it.

For fields with no column, such as computed or renamed ones, the audit uses responses. The recorder marks a string that is an ISO 8601 date and time with an offset or `Z` as `string:timestamp`, and a date alone (`YYYY-MM-DD`) as `string:date`, instead of `string`. A time with no zone stays `string`, since it would parse as a naive datetime. A field is a timestamp only if every recorded value has the same mark and there are at least two responses; `string:date` gives `date`. Everywhere else the comparison reads both marks as `string`.

- *Alternative: name patterns (`_at`, `_date`).* A name says nothing about what the field holds, so names stay a hint for review, not evidence.

### D2. Nested keys come from the recorded key paths

The recorder already records each key path inside objects and lists, such as `[].teachers[].display_name`, so no new record format is needed. The audit reads the keys one level below an untyped field, `teachers[].` or `owner.`, merged across every action that returns the model. Only names and types are recorded, which the evidence requirement allows.

### D3. A match needs a model that holds every recorded key

An untyped field matches a model when every recorded nested key is one of the model's properties and the field has at least three recorded keys. Duplicate model names, which the previous change renamed apart, count once per name. When one model qualifies, the finding names it. When several do, it lists them all as candidates; `Course.teachers` matches `UserDisplay`, `User`, `UserProgress` and `MultipleGradeableStudent`, and 34 fields were ambiguous in the first audit. When none does, it reports nothing. Each `untyped_object` finding is reviewed before the sweep applies it, as mined enum values were (D6 of `fix-response-allowed-values`). For an ambiguous one, the reviewer names the model in a choices file (`{ model, field, to }` entries) passed to `script/api_docs_sweep --choices`; the sweep skips it without an entry.

- *Alternative: only an unambiguous match.* It would leave `Course.teachers` and the other user objects untyped.
- *Alternative: break ties by the `*_json` helper that builds the key.* `user_display_json` names `UserDisplay`, but the tracer doesn't link nested keys to helpers, and the name is a heuristic.

### D4. `CourseEnrollment` is its own model

The course listing's enrollments are a summary, not an `Enrollment`, so `courses_controller.rb` documents a `CourseEnrollment` model and `Course.enrollments` refers to it. Its fields come from `default_enrollment_attributes`, `total_scores` and the grading period scores in `course_json.rb`. `type` lists `Enrollment::SIS_TYPES`' values: `student`, `teacher`, `ta`, `observer` and `designer`. The enum check from the previous change then enforces them against the code.

### D5. `html_url` stays, with a description

`Course.html_url` is returned only when the course JSON builder includes URLs. Its description names the endpoints that return it. The type doesn't change, and the integration's fallback stays.

### D6. Sweep, exceptions and lint

The codemod gains `set_type(model, field, "datetime" | "date")` and `set_ref(model, field, model, array:)`. A timestamp column on the model's own table is an automatic fix; a column found only on other tables, or a timestamp seen only in responses, is for review. The sweep runs the reviewed findings, and anything rejected goes in `exceptions.yml` with a reason. `script/api_docs_lint` reports `string_should_be_datetime` from columns for what a change introduces. `untyped_object` needs responses, so it stays in the audit only, like `unseen_field`.

### D7. Client regeneration is a breaking change

The client is regenerated from fork `master` at the merge commit, the same way as before. Timestamps become `datetime` or `date`, and matched objects become models. Code reading these as strings or dicts breaks. The client is unpublished, so that's accepted, with no version bump and no compatibility shims. The GET contract test is the check that no `datetime` field holds a non-timestamp value in practice.

### D8. Branches

| Repo | Branch | From |
|---|---|---|
| canvas-lms | `chore/api-docs-typed-fields` | `master` |
| canvas-lms-python-client | `fix/typed-timestamps-and-objects` | `main`, after the fork branch is merged |

## Risks / Trade-offs

- [A `datetime` field sometimes holds `""` or free text, and the client then fails to parse it] → The response rule needs every recorded value to be a timestamp, and the contract test runs every GET as four roles. A field that fails goes back to `string`, listed with a reason.
- [An ambiguous match needs a choice] → The finding lists every candidate, and the reviewer's choice must be one of them.
- [A wrong model match types a field badly] → Each match is reviewed, and the contract test parses real responses.
- [A `date` column documented as `datetime`, or the reverse] → The column type decides which, and the adapter maps both.
