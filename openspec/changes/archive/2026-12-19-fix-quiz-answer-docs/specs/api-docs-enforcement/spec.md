# Spec Delta

## ADDED Requirements

### Requirement: Required fields are checked in spec responses
When the response check is enabled, an API spec SHALL fail when a successful response holds an object that lacks a field its documented model requires, unless the exceptions file lists the finding.

#### Scenario: Required field left out
- **GIVEN** the response check is enabled and `Answer` is documented as requiring `answer_weight`
- **WHEN** an API spec receives a quiz question whose answers hold `weight` and not `answer_weight`
- **THEN** the example fails and names the action, the model and the field

#### Scenario: Optional field left out
- **GIVEN** the response check is enabled
- **WHEN** an API spec receives a response without a field its model documents as optional
- **THEN** the example is unaffected
