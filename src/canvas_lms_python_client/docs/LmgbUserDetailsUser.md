# LmgbUserDetailsUser

The user

## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**sections** | [**List[LmgbUserDetailsUserSectionsInner]**](LmgbUserDetailsUserSectionsInner.md) | The sections of the course the user is enrolled in, ordered by name | [optional] 
**last_login** | **datetime** | When the user last logged in with any of their logins, or null if never | [optional] 

## Example

```python
from canvas_lms_python_client.models.lmgb_user_details_user import LmgbUserDetailsUser

# TODO update the JSON string below
json = "{}"
# create an instance of LmgbUserDetailsUser from a JSON string
lmgb_user_details_user_instance = LmgbUserDetailsUser.from_json(json)
# print the JSON string representation of the object
print(LmgbUserDetailsUser.to_json())

# convert the object into a dict
lmgb_user_details_user_dict = lmgb_user_details_user_instance.to_dict()
# create an instance of LmgbUserDetailsUser from a dict
lmgb_user_details_user_from_dict = LmgbUserDetailsUser.from_dict(lmgb_user_details_user_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


