# Proposal

## Why

The Canvas Home Assistant integration works around three gaps in the client, and each comes from the fork's API docs:

- `Submission.cached_due_date` is documented as a plain string, so the integration parses the timestamp itself. Canvas returns an ISO 8601 timestamp from a `datetime` column.
- `Course.teachers` is documented as an array of untyped objects, so the integration reads each teacher as a dict and checks every key. Canvas returns user display objects, a documented model (`UserDisplay`).
- `Course.enrollments` points to the full `Enrollment` model, but the course listing returns a short summary whose `type` is `student`, `teacher`, `ta`, `observer` or `designer`. `Enrollment` documents `type` as `StudentEnrollment` and so on. The integration compares against `student`, a value the docs never list.

These are not one-offs. The fork documents about 89 `_at` or `_date` fields as plain strings and about 85 arrays as untyped objects. Fixing the three fields alone would leave the pattern in place, so the audit, lint and sweep handle each kind across every API, as they did for enum values and number types.

The integration also builds a course URL when `html_url` is missing. Canvas leaves `html_url` out of the course listing, so that fallback stays; the docs only need to say when the field is returned.

## What Changes

**Fork (canvas-lms, on a branch from `master`):**
- Timestamps:
  - The audit and `script/api_docs_lint` report `string_should_be_datetime` for a field documented as `string` when the model's column is `datetime`, `timestamp` or `date`.
  - The audit also reports it when every recorded value of the field is an ISO 8601 timestamp. The recorder notes that a string has the timestamp shape without recording the value.
- Nested objects:
  - The recorder records the key names and JSON types inside objects and arrays of objects, not only top-level keys.
  - The audit reports `untyped_object` for a field documented as `object`, or an array of `object`, whose recorded keys all belong to one documented model, and names that model.
- Course enrollments get their own model, `CourseEnrollment`, with `type` listing `student`, `teacher`, `ta`, `observer` and `designer`, so the existing enum checks enforce it.
- `Course.html_url` says which endpoints return it.
- The sweep applies the findings in the controller docs: timestamps become `datetime`, and untyped objects become a `$ref` to the named model after review. Anything not fixed is listed in the exceptions file with a reason.

**Client (canvas-lms-python-client, on a branch from `main`):**
- **BREAKING:** regenerated from fork `master` at a pinned commit. Timestamp fields become `datetime`, so code reading them as strings breaks. Untyped object fields become models, so code reading them as dicts breaks. The client is unpublished, so there is no version bump.
- Model tests parse a captured course listing and submissions into typed teachers, course enrollments and due dates.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `api-docs-audit`: the evidence records nested key names and types and a timestamp shape for strings; the audit reports `string_should_be_datetime` and `untyped_object`.
- `api-docs-enforcement`: the lint reports a change that documents a timestamp column as a plain string.
- `api-docs-sweep`: after the sweep, each timestamp field is `datetime` and each untyped object is typed, or listed as an exception.
- `typed-operation-responses`: timestamps deserialize as `datetime`, and documented nested objects as their models.

## Impact

- Fork: `lib/api_docs_audit/` (recorder, evidence, comparison, lint, codemod, column types), controller docs across the API, `lib/api_docs_audit/exceptions.yml`, `doc/api_docs_audit/enforcement.md`.
- Client: the regenerated package and new model tests.
- Not in scope: the Home Assistant integration. A follow-up change there drops `_parse_due` and `teacher_names` and reads the typed fields once the client lands.
