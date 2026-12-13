# AssignmentRubricRating



## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**points** | **float** |  | [optional] 
**id** | **str** |  | [optional] 
**description** | **str** |  | [optional] 
**long_description** | **str** |  | [optional] 
**color** | **str** |  | [optional] 
**mastery** | **bool** |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.assignment_rubric_rating import AssignmentRubricRating

# TODO update the JSON string below
json = "{}"
# create an instance of AssignmentRubricRating from a JSON string
assignment_rubric_rating_instance = AssignmentRubricRating.from_json(json)
# print the JSON string representation of the object
print(AssignmentRubricRating.to_json())

# convert the object into a dict
assignment_rubric_rating_dict = assignment_rubric_rating_instance.to_dict()
# create an instance of AssignmentRubricRating from a dict
assignment_rubric_rating_from_dict = AssignmentRubricRating.from_dict(assignment_rubric_rating_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


