# LmgbUserDetails

A user's details for the Learning Mastery Gradebook, in the context of a course

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**course** | [**LmgbUserDetailsCourse**](LmgbUserDetailsCourse.md) |  | 
**user** | [**LmgbUserDetailsUser**](LmgbUserDetailsUser.md) |  | 

## Example

```python
from canvas_lms_python_client.models.lmgb_user_details import LmgbUserDetails

# TODO update the JSON string below
json = "{}"
# create an instance of LmgbUserDetails from a JSON string
lmgb_user_details_instance = LmgbUserDetails.from_json(json)
# print the JSON string representation of the object
print(LmgbUserDetails.to_json())

# convert the object into a dict
lmgb_user_details_dict = lmgb_user_details_instance.to_dict()
# create an instance of LmgbUserDetails from a dict
lmgb_user_details_from_dict = LmgbUserDetails.from_dict(lmgb_user_details_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


