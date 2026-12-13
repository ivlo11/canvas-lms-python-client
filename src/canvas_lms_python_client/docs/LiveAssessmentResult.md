# LiveAssessmentResult

A pass/fail results for a student

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **str** | A unique identifier for this result | [optional] 
**passed** | **bool** | Whether the user passed or not | [optional] 
**assessed_at** | **datetime** | When this result was recorded | [optional] 
**links** | [**ResultLinks**](ResultLinks.md) |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.live_assessment_result import LiveAssessmentResult

# TODO update the JSON string below
json = "{}"
# create an instance of LiveAssessmentResult from a JSON string
live_assessment_result_instance = LiveAssessmentResult.from_json(json)
# print the JSON string representation of the object
print(LiveAssessmentResult.to_json())

# convert the object into a dict
live_assessment_result_dict = live_assessment_result_instance.to_dict()
# create an instance of LiveAssessmentResult from a dict
live_assessment_result_from_dict = LiveAssessmentResult.from_dict(live_assessment_result_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


