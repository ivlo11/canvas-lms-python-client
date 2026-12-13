# OutcomeResultAlignment

An asset aligned with this outcome

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **str** | A unique identifier for this alignment | [optional] 
**name** | **str** | The name of this alignment | [optional] 
**html_url** | **str** | (Optional) A URL for details about this alignment | [optional] 

## Example

```python
from canvas_lms_python_client.models.outcome_result_alignment import OutcomeResultAlignment

# TODO update the JSON string below
json = "{}"
# create an instance of OutcomeResultAlignment from a JSON string
outcome_result_alignment_instance = OutcomeResultAlignment.from_json(json)
# print the JSON string representation of the object
print(OutcomeResultAlignment.to_json())

# convert the object into a dict
outcome_result_alignment_dict = outcome_result_alignment_instance.to_dict()
# create an instance of OutcomeResultAlignment from a dict
outcome_result_alignment_from_dict = OutcomeResultAlignment.from_dict(outcome_result_alignment_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


