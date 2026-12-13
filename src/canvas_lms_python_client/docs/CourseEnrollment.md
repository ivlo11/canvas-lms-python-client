# CourseEnrollment

The current user's enrollment in a course, as a course listing includes it. It is a summary, not an Enrollment.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**type** | **str** | The kind of enrollment, as its SIS type. | [optional] 
**role** | **str** | The name of the enrollment&#39;s role. | [optional] 
**role_id** | **int** | The ID of the enrollment&#39;s role. | [optional] 
**user_id** | **int** | The ID of the enrolled user. | [optional] 
**enrollment_state** | **str** | The state of the enrollment. | [optional] 
**limit_privileges_to_course_section** | **bool** | Whether the user can only see users and grades in their own sections. | [optional] 
**associated_user_id** | **int** | For an observer enrollment that observes a student, the ID of that student. | [optional] 
**current_grading_period_id** | **int** | For a student enrollment, with include[]&#x3D;current_grading_period_scores, the ID of the current grading period. | [optional] 
**current_grading_period_title** | **str** | For a student enrollment, with include[]&#x3D;current_grading_period_scores, the title of the current grading period. | [optional] 
**has_grading_periods** | **bool** | For a student enrollment, with include[]&#x3D;current_grading_period_scores, whether the course has grading periods. | [optional] 
**multiple_grading_periods_enabled** | **bool** | The same as has_grading_periods, kept for backwards compatibility. | [optional] 
**totals_for_all_grading_periods_option** | **bool** | For a student enrollment, with include[]&#x3D;current_grading_period_scores, whether totals for all grading periods are shown. | [optional] 
**computed_current_score** | **float** | With include[]&#x3D;total_scores, for a student enrollment: The student&#39;s current score or grade in the course. | [optional] 
**computed_current_grade** | **str** | With include[]&#x3D;total_scores, for a student enrollment: The student&#39;s current score or grade in the course. | [optional] 
**unposted_current_score** | **float** | With include[]&#x3D;total_scores, for a student enrollment: The student&#39;s current score or grade including unposted grades, for users who can manage or view all grades. | [optional] 
**unposted_current_grade** | **str** | With include[]&#x3D;total_scores, for a student enrollment: The student&#39;s current score or grade including unposted grades, for users who can manage or view all grades. | [optional] 
**computed_final_score** | **float** | With include[]&#x3D;total_scores, for a student enrollment: The student&#39;s final score or grade in the course. | [optional] 
**computed_final_grade** | **str** | With include[]&#x3D;total_scores, for a student enrollment: The student&#39;s final score or grade in the course. | [optional] 
**unposted_final_score** | **float** | With include[]&#x3D;total_scores, for a student enrollment: The student&#39;s final score or grade including unposted grades, for users who can manage or view all grades. | [optional] 
**unposted_final_grade** | **str** | With include[]&#x3D;total_scores, for a student enrollment: The student&#39;s final score or grade including unposted grades, for users who can manage or view all grades. | [optional] 
**computed_current_letter_grade** | **str** | With include[]&#x3D;total_scores, for a student enrollment, when the user can&#39;t view all grades: the letter grade for the current score, if quantitative data is restricted. | [optional] 
**override_score** | **float** | With include[]&#x3D;total_scores, for a student enrollment, when the user can manage or view all grades: the course override score, if set. | [optional] 
**override_grade** | **str** | With include[]&#x3D;total_scores, for a student enrollment, when the user can manage or view all grades: the course override grade, if set. | [optional] 
**current_period_computed_current_score** | **float** | With include[]&#x3D;current_grading_period_scores, for a student enrollment: The student&#39;s current score or grade in the current grading period. | [optional] 
**current_period_computed_current_grade** | **str** | With include[]&#x3D;current_grading_period_scores, for a student enrollment: The student&#39;s current score or grade in the current grading period. | [optional] 
**current_period_unposted_current_score** | **float** | With include[]&#x3D;current_grading_period_scores, for a student enrollment: The student&#39;s current score or grade in the current grading period including unposted grades, for users who can manage or view all grades. | [optional] 
**current_period_unposted_current_grade** | **str** | With include[]&#x3D;current_grading_period_scores, for a student enrollment: The student&#39;s current score or grade in the current grading period including unposted grades, for users who can manage or view all grades. | [optional] 
**current_period_computed_final_score** | **float** | With include[]&#x3D;current_grading_period_scores, for a student enrollment: The student&#39;s final score or grade in the current grading period. | [optional] 
**current_period_computed_final_grade** | **str** | With include[]&#x3D;current_grading_period_scores, for a student enrollment: The student&#39;s final score or grade in the current grading period. | [optional] 
**current_period_unposted_final_score** | **float** | With include[]&#x3D;current_grading_period_scores, for a student enrollment: The student&#39;s final score or grade in the current grading period including unposted grades, for users who can manage or view all grades. | [optional] 
**current_period_unposted_final_grade** | **str** | With include[]&#x3D;current_grading_period_scores, for a student enrollment: The student&#39;s final score or grade in the current grading period including unposted grades, for users who can manage or view all grades. | [optional] 
**current_period_override_score** | **float** | With include[]&#x3D;current_grading_period_scores, for a student enrollment, when the user can manage or view all grades: the override score in the current grading period, if set. | [optional] 
**current_period_override_grade** | **str** | With include[]&#x3D;current_grading_period_scores, for a student enrollment, when the user can manage or view all grades: the override grade in the current grading period, if set. | [optional] 

## Example

```python
from canvas_lms_python_client.models.course_enrollment import CourseEnrollment

# TODO update the JSON string below
json = "{}"
# create an instance of CourseEnrollment from a JSON string
course_enrollment_instance = CourseEnrollment.from_json(json)
# print the JSON string representation of the object
print(CourseEnrollment.to_json())

# convert the object into a dict
course_enrollment_dict = course_enrollment_instance.to_dict()
# create an instance of CourseEnrollment from a dict
course_enrollment_from_dict = CourseEnrollment.from_dict(course_enrollment_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


