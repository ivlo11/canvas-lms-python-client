# AnswerVariablesInnerValue

The value of the variable. A string formatted to the variable's scale, or a number when the question declares no such variable.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------

## Example

```python
from canvas_lms_python_client.models.answer_variables_inner_value import AnswerVariablesInnerValue

# TODO update the JSON string below
json = "{}"
# create an instance of AnswerVariablesInnerValue from a JSON string
answer_variables_inner_value_instance = AnswerVariablesInnerValue.from_json(json)
# print the JSON string representation of the object
print(AnswerVariablesInnerValue.to_json())

# convert the object into a dict
answer_variables_inner_value_dict = answer_variables_inner_value_instance.to_dict()
# create an instance of AnswerVariablesInnerValue from a dict
answer_variables_inner_value_from_dict = AnswerVariablesInnerValue.from_dict(answer_variables_inner_value_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


