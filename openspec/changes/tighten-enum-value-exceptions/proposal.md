# Proposal

## Why

The client's GET contract test fails three feature flag operations as admin. Canvas returns `FeatureFlag.state` `hidden` to site admins, and the fork documents only `off`, `allowed`, `allowed_on` and `on`. The enum checks added in `fix-response-allowed-values` should have caught this. They didn't, for reasons that also affect other fields:

- **The code search is too loose and misses real values.** When a model's own files hold no values for a field, the search falls back to any string assigned to a field of that name anywhere under `app` and `lib`. For `FeatureFlag.state`, that finds 23 workflow states from other models, such as `graded` and `invited`. It doesn't find `hidden`, because `Feature::VALID_STATES` lists constants rather than string literals and feature states are set in `config/feature_flags/*.yml`. `Collaborator.type`, `CommunicationChannel.type` and `Group.role` get the same unrelated noise.
- **Exceptions are field-wide.** Faced with that noise, the sweep listed 10 fields with `not_returned` and no value. An entry matches every finding with the keys it names, so each of those 10 entries mutes every value of its field, now and in future, including real ones.
- **Response evidence can't overrule an exception.** The audit did report `hidden` from recorded responses. The exception was keyed to code-search evidence, so it didn't match that finding. But nothing flags an exception that a response contradicts, and the finding sat among 123 other unlisted ones from the audit's last run. A manual audit that never ends clean stops being read.

## What Changes

**Fork (canvas-lms, on a branch from `master`):**
- An `undocumented_value` exception names the value. The exceptions loader rejects one that doesn't. The 10 field-wide entries are replaced by one entry for each value, or removed when the code search no longer reports the value.
- Values found only by the tree-wide fallback are reported as a note that never fails a check, like `unchecked_enum`. Values from the model's own files, the helpers its actions reach and its declarations still fail.
- The code search resolves an array of constants to the strings the constants hold, so `VALID_STATES = [STATE_ON, ..., STATE_HIDDEN]` gives its values.
- The audit reports `contradicted_exception` when a `not_returned` entry lists a value that a recorded response holds, and doesn't let that entry list the finding.
- `FeatureFlag.state` documents `hidden`, with a description that says only site admins see it. `disabled` is documented, or listed with a value-specific reason, after checking whether the API returns it.
- The audit's remaining unlisted findings are fixed in the docs or listed with a reason, so a run ends with none.

**Client (canvas-lms-python-client, on a branch from `main`):**
- Regenerated from fork `master` at a pinned commit, after `type-timestamps-and-nested-objects` lands. `FeatureFlag.state` accepts `hidden`.
- A model test parses a captured admin feature flag listing that holds `hidden`.
- The admin GET contract run has no parse failures.

**Home Assistant integration:** a separate change in canvas-lms-homeassistant, `adopt-typed-client`, pins the client from this change. It also replaces `_parse_due` and `teacher_names` with reads of the typed fields that `type-timestamps-and-nested-objects` adds. The integration doesn't read feature flags, so this change alone needs nothing there.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `api-docs-enforcement`: exceptions for values name the value; values found only by the tree-wide search don't fail; constants that list other constants count.
- `api-docs-audit`: the audit reports a `not_returned` exception that a recorded response contradicts.
- `api-docs-sweep`: the audit ends with no unlisted findings, and the admin contract check covers hidden feature flags.

## Impact

- Fork:
  - `lib/api_docs_audit/` (`enum_values.rb`, `exceptions.rb`, `comparison.rb`, `lint.rb`), `script/api_docs_audit`
  - `lib/api_docs_audit/exceptions.yml`, `doc/api_docs_audit/enforcement.md`
  - `app/controllers/feature_flags_controller.rb`, plus the controller docs for whichever of the 123 unlisted findings get fixed
- Client: the regenerated package, a new fixture and model test.
- Depends on the client PR for `type-timestamps-and-nested-objects` landing on `main` first, since both regenerate the same files.
