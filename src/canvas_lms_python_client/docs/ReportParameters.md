# ReportParameters

The parameters returned will vary for each report.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**enrollment_term_id** | [**ReportParametersEnrollmentTermId**](ReportParametersEnrollmentTermId.md) |  | [optional] 
**include_deleted** | **bool** | If true, deleted objects will be included. If false, deleted objects will be omitted. | [optional] 
**course_id** | **int** | The id of the course to report on | [optional] 
**order** | **str** | The sort order for the csv, Options: &#39;users&#39;, &#39;courses&#39;, &#39;outcomes&#39;. | [optional] 
**users** | **bool** | If true, user data will be included. If false, user data will be omitted. | [optional] 
**accounts** | **bool** | If true, account data will be included. If false, account data will be omitted. | [optional] 
**terms** | **bool** | If true, term data will be included. If false, term data will be omitted. | [optional] 
**courses** | **bool** | If true, course data will be included. If false, course data will be omitted. | [optional] 
**sections** | **bool** | If true, section data will be included. If false, section data will be omitted. | [optional] 
**enrollments** | **bool** | If true, enrollment data will be included. If false, enrollment data will be omitted. | [optional] 
**groups** | **bool** | If true, group data will be included. If false, group data will be omitted. | [optional] 
**xlist** | **bool** | If true, data for crosslisted courses will be included. If false, data for crosslisted courses will be omitted. | [optional] 
**sis_terms_csv** | **int** |  | [optional] 
**sis_accounts_csv** | **int** |  | [optional] 
**include_enrollment_state** | **bool** | If true, enrollment state will be included. If false, enrollment state will be omitted. Defaults to false. | [optional] 
**enrollment_state** | **List[str]** | Include enrollment state. Defaults to &#39;all&#39; Options: [&#39;active&#39;| &#39;invited&#39;| &#39;creation_pending&#39;| &#39;deleted&#39;| &#39;rejected&#39;| &#39;completed&#39;| &#39;inactive&#39;| &#39;all&#39;] | [optional] 
**start_at** | **datetime** | The beginning date for submissions. Max time range is 2 weeks. | [optional] 
**end_at** | **datetime** | The end date for submissions. Max time range is 2 weeks. | [optional] 
**error** | **str** |  | [optional] 
**param** | **str** |  | [optional] 
**enrollment_ids** | **List[object]** |  | [optional] 
**section_ids** | **List[object]** |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.report_parameters import ReportParameters

# TODO update the JSON string below
json = "{}"
# create an instance of ReportParameters from a JSON string
report_parameters_instance = ReportParameters.from_json(json)
# print the JSON string representation of the object
print(ReportParameters.to_json())

# convert the object into a dict
report_parameters_dict = report_parameters_instance.to_dict()
# create an instance of ReportParameters from a dict
report_parameters_from_dict = ReportParameters.from_dict(report_parameters_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


