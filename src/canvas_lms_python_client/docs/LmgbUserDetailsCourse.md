# LmgbUserDetailsCourse

The course

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**name** | **str** | The name of the course | [optional] 

## Example

```python
from canvas_lms_python_client.models.lmgb_user_details_course import LmgbUserDetailsCourse

# TODO update the JSON string below
json = "{}"
# create an instance of LmgbUserDetailsCourse from a JSON string
lmgb_user_details_course_instance = LmgbUserDetailsCourse.from_json(json)
# print the JSON string representation of the object
print(LmgbUserDetailsCourse.to_json())

# convert the object into a dict
lmgb_user_details_course_dict = lmgb_user_details_course_instance.to_dict()
# create an instance of LmgbUserDetailsCourse from a dict
lmgb_user_details_course_from_dict = LmgbUserDetailsCourse.from_dict(lmgb_user_details_course_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


