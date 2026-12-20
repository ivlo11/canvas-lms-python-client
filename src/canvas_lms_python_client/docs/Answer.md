# Answer


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | [**AnswerId**](AnswerId.md) |  | [optional] 
**answer_text** | **str** | Used when writing an answer. The text of the answer, or the correct result for a formula question. Returned only for question types whose answers are stored as sent, such as essay questions; otherwise read text, or answer for a formula question. | [optional] 
**answer_weight** | [**AnswerAnswerWeight**](AnswerAnswerWeight.md) |  | [optional] 
**answer_comments** | **str** | Used when writing an answer. Specific contextual comments for a particular answer. Returned only for question types whose answers are stored as sent, such as essay questions; otherwise read comments. | [optional] 
**text_after_answers** | **str** | Used in missing word questions.  The text to follow the missing word | [optional] 
**answer_match_left** | **str** | Used when writing an answer to a matching question.  The static value of the answer that will be displayed on the left for students to match for. Returned as left. | [optional] 
**answer_match_right** | **str** | Used when writing an answer to a matching question. The correct match for the value given in answer_match_left.  Will be displayed in a dropdown with the other answer_match_right values. Returned as right. | [optional] 
**matching_answer_incorrect_matches** | **str** | Used in matching questions. A list of distractors, delimited by new lines ( ) that will be seeded with all the answer_match_right values. | [optional] 
**numerical_answer_type** | **str** | Used in numerical questions.  Values can be &#39;exact_answer&#39;, &#39;range_answer&#39;, or &#39;precision_answer&#39;. | [optional] 
**exact** | **float** | Used in numerical questions of type &#39;exact_answer&#39;.  The value the answer should equal. | [optional] 
**margin** | **float** | Used in numerical questions of type &#39;exact_answer&#39;. The margin of error allowed for the student&#39;s answer. | [optional] 
**approximate** | **float** | Used in numerical questions of type &#39;precision_answer&#39;.  The value the answer should equal. | [optional] 
**precision** | **int** | Used in numerical questions of type &#39;precision_answer&#39;. The numerical precision that will be used when comparing the student&#39;s answer. | [optional] 
**start** | **float** | Used in numerical questions of type &#39;range_answer&#39;. The start of the allowed range (inclusive). | [optional] 
**end** | **float** | Used in numerical questions of type &#39;range_answer&#39;. The end of the allowed range (inclusive). | [optional] 
**blank_id** | **str** | Used in fill in multiple blank and multiple dropdowns questions. The name of the blank the answer belongs to, as written in brackets in the question text. | [optional] 
**left** | **str** | Returned for matching questions. The value displayed on the left for students to match for. | [optional] 
**right** | **str** | Returned for matching questions. The correct match for left. | [optional] 
**left_html** | **str** | Returned for matching questions whose left value was written as HTML. The HTML of left. | [optional] 
**match_id** | **int** | Returned for matching questions. The ID of the correct match in the question&#39;s matches. | [optional] 
**answer** | **float** | Returned for formula questions. The correct result for this set of variables. | [optional] 
**variables** | [**List[AnswerVariablesInner]**](AnswerVariablesInner.md) | Returned for formula questions. The value of each variable in this answer. | [optional] 
**html** | **str** | The HTML of the answer, for multiple choice, multiple answers and matching questions. | [optional] 
**weight** | **float** | The correctness of the answer: 100 for a correct answer and 0 for an incorrect one. Not returned for matching questions, or to students. | [optional] 
**comments** | **str** | Contextual comments for this answer. Not returned for formula questions, or to students. | [optional] 
**comments_html** | **str** | The HTML of the comments. Not returned for formula questions, or to students. | [optional] 
**text** | **str** | The text of the answer. Not returned for formula questions. | [optional] 

## Example

```python
from canvas_lms_python_client.models.answer import Answer

# TODO update the JSON string below
json = "{}"
# create an instance of Answer from a JSON string
answer_instance = Answer.from_json(json)
# print the JSON string representation of the object
print(Answer.to_json())

# convert the object into a dict
answer_dict = answer_instance.to_dict()
# create an instance of Answer from a dict
answer_from_dict = Answer.from_dict(answer_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


