# AnswerId

The unique identifier for the answer.  Do not supply if this answer is part of a new question. A string when the answer was last written with a string id, as a form-encoded request sends.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------

## Example

```python
from canvas_lms_python_client.models.answer_id import AnswerId

# TODO update the JSON string below
json = "{}"
# create an instance of AnswerId from a JSON string
answer_id_instance = AnswerId.from_json(json)
# print the JSON string representation of the object
print(AnswerId.to_json())

# convert the object into a dict
answer_id_dict = answer_id_instance.to_dict()
# create an instance of AnswerId from a dict
answer_id_from_dict = AnswerId.from_dict(answer_id_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


