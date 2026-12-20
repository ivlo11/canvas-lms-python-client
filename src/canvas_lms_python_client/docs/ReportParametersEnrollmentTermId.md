# ReportParametersEnrollmentTermId

The canvas id of the term to get grades from. Returned as sent, so it can be a string, such as 'active_terms' or a comma-separated list of ids

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------

## Example

```python
from canvas_lms_python_client.models.report_parameters_enrollment_term_id import ReportParametersEnrollmentTermId

# TODO update the JSON string below
json = "{}"
# create an instance of ReportParametersEnrollmentTermId from a JSON string
report_parameters_enrollment_term_id_instance = ReportParametersEnrollmentTermId.from_json(json)
# print the JSON string representation of the object
print(ReportParametersEnrollmentTermId.to_json())

# convert the object into a dict
report_parameters_enrollment_term_id_dict = report_parameters_enrollment_term_id_instance.to_dict()
# create an instance of ReportParametersEnrollmentTermId from a dict
report_parameters_enrollment_term_id_from_dict = ReportParametersEnrollmentTermId.from_dict(report_parameters_enrollment_term_id_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


