## ADDED Requirements

### Requirement: Responses overrule not_returned exceptions
The audit SHALL report `contradicted_exception` for each `not_returned` exceptions entry whose value a recorded response holds for the same model and field. It SHALL NOT treat the response's `undocumented_value` finding as listed by that entry, and SHALL exit non-zero while any is reported.

#### Scenario: Hidden feature flag
- **GIVEN** an exceptions entry for `FeatureFlag.state` value `hidden` with reason `not_returned`
- **WHEN** the audit runs with a recorded admin response whose feature flag state is `hidden`
- **THEN** it reports `contradicted_exception` for the entry and `undocumented_value` for `hidden`
- **AND** exits non-zero

#### Scenario: Value no response holds
- **GIVEN** an exceptions entry for the submission state `deleted` with reason `not_returned`
- **WHEN** the audit runs and no recorded response holds `deleted`
- **THEN** it reports nothing for the entry
