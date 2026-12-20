# Design

## Context

See proposal.md for why. Relevant state of the fork's `lib/api_docs_audit` on `master` (`bf3d7d8`):

- `EnumValues#mined_values` reads literals and field-named constants from the model's files and the files its actions reach. When those hold none, it falls back to every file under `app` and `lib` that assigns or compares a field of the same name (`tree_index`, `tree_constants`). Both come back as `source: "mined"`, so a fallback value fails the lint exactly like a scoped one.
- `literal_values` drops constant references (`const_path_ref`, `var_ref` are in `NON_LITERAL`). So `VALID_STATES = [STATE_ON, …, STATE_HIDDEN]` in `lib/feature.rb` gives nothing. `state == Feature::STATE_ON` in `app/models/feature_flag.rb` gives nothing either.
- An `Exceptions` entry matches when every key it gives, other than `reason`, equals the finding's value. Ten `undocumented_value` entries give `evidence: mined`, `model` and `field`, so they match every mined value of the field. They don't match a response finding, whose evidence is `response`.
- `script/api_docs_audit` exits non-zero on unlisted findings and lists stale entries. It runs by hand against recorded evidence. Its last run left 123 unlisted findings: 120 `unseen_field`, `FeatureFlag.state` `hidden` ×2 from responses, and `ReportParameters.enrollment_term_id` `type_conflict`.
- CI runs only `script/api_docs_lint` and the `Lint/ApiDocs` cop.

Running the code search on the ten excepted fields reports 73 values. Each one comes from the tree-wide fallback, and none is `hidden`.

## Goals / Non-Goals

**Goals:**
- A value the code search reports for a field comes from code tied to the model. Noise from other models doesn't fail checks and doesn't need exceptions.
- An exception silences one value, never a field.
- A recorded response showing a value reveals any exception that says the value isn't returned.
- The full audit ends clean, so its next finding is noticed.

**Non-Goals:**
- Reading values from YAML or other config files. Response evidence covers values set there (D5).
- Running the full audit in CI. It needs recorded spec responses, and recording takes hours. The lint stays the CI gate.
- Changing which findings `new_field` and `unseen_field` exceptions cover. They describe fields, not values, so a field-wide entry is the right shape for them.

## Decisions

### D1. `undocumented_value` entries must name `observed`

`Exceptions#initialize` rejects an `undocumented_value` entry without `observed`, in the same way it rejects an entry without a reason. The ten field-wide entries are replaced after D2 and D3 run. Each value the scoped search still reports gets its own entry, and the rest are dropped.

*Alternative:* keep field-wide entries but warn. Rejected, because a field-wide entry is exactly what muted `hidden`, and a warning in a passing run goes unread.

*Alternative:* require `observed` for all kinds. Rejected, because the other kinds describe fields or actions and have no single value.

### D2. Tree-wide fallback values become a note

Values that only the tree-wide fallback finds are reported with kind `unscoped_value`. That kind joins `EnumValues::NOTE_KINDS`, which the audit and the lint already count but never fail on. The sweep's review list still shows them, so a person can add one that is real.

*Alternative:* drop the fallback. Rejected, because the fallback also finds real values for models whose code sets the field through a helper the tracer doesn't reach. Keeping it as a note keeps that lead without failing on noise.

*Alternative:* limit the fallback to files that name the model's class. Rejected, because `Collaborator.type` and `Group.role` noise comes from files that do name the class.

### D3. Constant references resolve

`literal_values` resolves a constant reference to the string the constant holds. It looks the name up in the current unit, then in its namespaces, then in the class a `Const::NAME` path names, using `CodeIndex`. An array of constants resolves element by element.

A scoped file that assigns or compares the field with `Klass::CONST` also brings `Klass`'s constants named after the field into the scoped search. `feature_flag.rb` compares `state` with `Feature::STATE_ON`, so `Feature::VALID_STATES` becomes a scoped source. It yields `on`, `allowed`, `allowed_on`, `hidden` and `disabled`. `off` comes from the model's own comparison with `Feature::STATE_OFF`.

*Alternative:* hard-code `FeatureFlag.state` to `Feature::VALID_STATES`. Rejected by the no-mapping-file rule in `api-docs-enforcement`, and it fixes one field rather than the pattern.

### D4. `contradicted_exception` in the audit

After building findings, the audit checks each `not_returned` entry. If a response finding with kind `undocumented_value` has the same model, field and observed value, the audit adds a `contradicted_exception` finding for the entry. The response finding then counts as unlisted, even if another key would let it match. This depends on D1, since an entry without a value can't be compared with a value.

The check lives in the audit, not the lint, because the lint has no recorded responses.

### D5. Values set only in config rely on response evidence

Feature states come from `config/feature_flags/*.yml`, and D3 only reaches them through `VALID_STATES`. Other config-backed enums may have no such constant. These are caught by recorded responses (the audit) and by the client's GET contract test, which is how `hidden` surfaced. The probe recorder already runs GETs as the seeded site admin, so hidden features are in the evidence.

### D6. `disabled` is checked, not assumed

After D3, `disabled` is reported like `hidden`. Whether the feature flag API can return it isn't settled. If the evidence and the code show it can, it is documented. If it can't, it is listed with `observed: disabled` and reason `not_returned`. D4 then keeps that entry honest.

### D7. Clearing the 123 unlisted findings

- The 120 `unseen_field` findings go through `script/api_docs_sweep --review`. "Absence does not remove documentation", so each one is listed with reason `unverifiable`, unless a probe can be added to see the field.
- `ReportParameters.enrollment_term_id` `type_conflict` is reviewed against the code. It is fixed if the docs are wrong, and listed with a reason if not.
- `FeatureFlag.state` is fixed by documenting `hidden`.

## Risks / Trade-offs

- **[Risk]** D3 adds real values the docs lack to other fields, beyond `FeatureFlag.state`. → They are findings this change should surface. Each one is fixed in the docs or listed by value with a reason, through the sweep's review.
- **[Risk]** Constant resolution follows a wrong class through a name that resolves differently at runtime. → Resolution uses the same lookup order as `EnumValues#resolve`. A value it gets wrong is a scoped finding that review can list by value.
- **[Trade-off]** Noise moves into notes instead of exceptions. A note is counted but never fails, so a real value found only by the fallback still needs a person to read the notes. → `enforcement.md` says to read `unscoped_value` notes when a sweep runs.
- **[Risk]** The client regeneration conflicts with the pending `type-timestamps-and-nested-objects` client PR. → The client half starts only after that PR merges, from the new `main`.

## Migration Plan

1. The fork PR into `master`: tooling (D1–D4) with its specs, then docs and exceptions (D5–D7), then the audit and lint run clean.
2. After `type-timestamps-and-nested-objects` merges into the client's `main`, regenerate the client from the merged fork `master` SHA and open the client PR into `main`.
3. Pin the client merge commit in the Home Assistant change `adopt-typed-client`.

Rollback: revert the fork merge. The client and integration pins stay on their previous SHAs until their own PRs merge.
