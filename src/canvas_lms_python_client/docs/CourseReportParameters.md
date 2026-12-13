# CourseReportParameters

The parameters returned will vary for each report.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**enrollment_term_id** | [**CourseReportParametersEnrollmentTermId**](CourseReportParametersEnrollmentTermId.md) |  | [optional] 
**error** | **str** |  | [optional] 
**param** | **str** |  | [optional] 
**enrollment_ids** | **List[object]** |  | [optional] 
**section_ids** | **List[object]** |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.course_report_parameters import CourseReportParameters

# TODO update the JSON string below
json = "{}"
# create an instance of CourseReportParameters from a JSON string
course_report_parameters_instance = CourseReportParameters.from_json(json)
# print the JSON string representation of the object
print(CourseReportParameters.to_json())

# convert the object into a dict
course_report_parameters_dict = course_report_parameters_instance.to_dict()
# create an instance of CourseReportParameters from a dict
course_report_parameters_from_dict = CourseReportParameters.from_dict(course_report_parameters_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


