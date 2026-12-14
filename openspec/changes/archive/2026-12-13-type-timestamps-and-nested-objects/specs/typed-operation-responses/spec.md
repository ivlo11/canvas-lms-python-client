## ADDED Requirements

### Requirement: Timestamps and nested objects deserialize as typed values
The client SHALL deserialize a field documented as `datetime` into a datetime, and a field that refers to a model, or a list of a model, into that model. It SHALL NOT return these as strings or untyped mappings.

#### Scenario: Course listing with teachers and enrollments
- **WHEN** a course listing that includes teachers and the student's enrollment is deserialized
- **THEN** each teacher is a `UserDisplay`, each enrollment is a `CourseEnrollment` whose `type` is `student`, and each has its documented fields

#### Scenario: Submission due date
- **WHEN** a submission with a `cached_due_date` is deserialized
- **THEN** `cached_due_date` is a timezone-aware datetime
