# AnswerAnswerWeight

Used when writing an answer. An integer to determine correctness of the answer. Incorrect answers should be 0, correct answers should be 100. Returned only for question types whose answers are stored as sent, such as essay questions, and as a string if it was sent as one; otherwise read weight.

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------

## Example

```python
from canvas_lms_python_client.models.answer_answer_weight import AnswerAnswerWeight

# TODO update the JSON string below
json = "{}"
# create an instance of AnswerAnswerWeight from a JSON string
answer_answer_weight_instance = AnswerAnswerWeight.from_json(json)
# print the JSON string representation of the object
print(AnswerAnswerWeight.to_json())

# convert the object into a dict
answer_answer_weight_dict = answer_answer_weight_instance.to_dict()
# create an instance of AnswerAnswerWeight from a dict
answer_answer_weight_from_dict = AnswerAnswerWeight.from_dict(answer_answer_weight_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


