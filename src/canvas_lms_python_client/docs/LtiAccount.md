# LtiAccount



## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **int** | the ID of the Account object | [optional] 
**name** | **str** | The display name of the account | [optional] 
**uuid** | **str** | The UUID of the account | [optional] 
**parent_account_id** | **int** | The account&#39;s parent ID, or null if this is the root account | [optional] 
**root_account_id** | **int** | The ID of the root account, or null if this is the root account | [optional] 
**workflow_state** | **str** | The state of the account. Can be &#39;active&#39; or &#39;deleted&#39;. | [optional] 
**course_count** | **int** |  | [optional] 
**course_template_id** | **int** |  | [optional] 
**default_group_storage_quota_mb** | **int** |  | [optional] 
**default_storage_quota_mb** | **int** |  | [optional] 
**default_time_zone** | **str** |  | [optional] 
**default_user_storage_quota_mb** | **int** |  | [optional] 
**global_id** | **int** |  | [optional] 
**horizon_account** | **bool** |  | [optional] 
**integration_id** | **str** |  | [optional] 
**lti_guid** | **str** |  | [optional] 
**sis_account_id** | **str** |  | [optional] 
**sis_import_id** | **int** |  | [optional] 
**sub_account_count** | **int** |  | [optional] 
**site_admin** | **bool** |  | [optional] 
**services** | **object** |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.lti_account import LtiAccount

# TODO update the JSON string below
json = "{}"
# create an instance of LtiAccount from a JSON string
lti_account_instance = LtiAccount.from_json(json)
# print the JSON string representation of the object
print(LtiAccount.to_json())

# convert the object into a dict
lti_account_dict = lti_account_instance.to_dict()
# create an instance of LtiAccount from a dict
lti_account_from_dict = LtiAccount.from_dict(lti_account_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


