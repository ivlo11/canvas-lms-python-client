# QuizzesQuizSubmissionQuestionsFlagResponse


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**quiz_submission_questions** | [**List[QuizSubmissionQuestion]**](QuizSubmissionQuestion.md) |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.quizzes_quiz_submission_questions_flag_response import QuizzesQuizSubmissionQuestionsFlagResponse

# TODO update the JSON string below
json = "{}"
# create an instance of QuizzesQuizSubmissionQuestionsFlagResponse from a JSON string
quizzes_quiz_submission_questions_flag_response_instance = QuizzesQuizSubmissionQuestionsFlagResponse.from_json(json)
# print the JSON string representation of the object
print(QuizzesQuizSubmissionQuestionsFlagResponse.to_json())

# convert the object into a dict
quizzes_quiz_submission_questions_flag_response_dict = quizzes_quiz_submission_questions_flag_response_instance.to_dict()
# create an instance of QuizzesQuizSubmissionQuestionsFlagResponse from a dict
quizzes_quiz_submission_questions_flag_response_from_dict = QuizzesQuizSubmissionQuestionsFlagResponse.from_dict(quizzes_quiz_submission_questions_flag_response_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


