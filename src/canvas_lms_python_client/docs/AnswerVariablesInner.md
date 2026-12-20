# AnswerVariablesInner


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**name** | **str** | The name of the variable. | [optional] 
**value** | [**AnswerVariablesInnerValue**](AnswerVariablesInnerValue.md) |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.answer_variables_inner import AnswerVariablesInner

# TODO update the JSON string below
json = "{}"
# create an instance of AnswerVariablesInner from a JSON string
answer_variables_inner_instance = AnswerVariablesInner.from_json(json)
# print the JSON string representation of the object
print(AnswerVariablesInner.to_json())

# convert the object into a dict
answer_variables_inner_dict = answer_variables_inner_instance.to_dict()
# create an instance of AnswerVariablesInner from a dict
answer_variables_inner_from_dict = AnswerVariablesInner.from_dict(answer_variables_inner_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


