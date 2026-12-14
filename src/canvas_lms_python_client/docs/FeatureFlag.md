# FeatureFlag



## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**context_type** | **str** | The type of object to which this flag applies (Account, Course, or User). (This field is not present if this FeatureFlag represents the global Canvas default) | [optional] 
**context_id** | **int** | The id of the object to which this flag applies (This field is not present if this FeatureFlag represents the global Canvas default) | [optional] 
**feature** | **str** | The feature this flag controls | [optional] 
**state** | **str** | The policy for the feature at this context.  can be &#39;off&#39;, &#39;allowed&#39;, &#39;allowed_on&#39;, &#39;on&#39;, or &#39;hidden&#39;. Only site admins see features in the &#39;hidden&#39; state. | [optional] 
**locked** | **bool** | If set, this feature flag cannot be changed in the caller&#39;s context because the flag is set &#39;off&#39; or &#39;on&#39; in a higher context | [optional] 
**hidden** | **bool** |  | [optional] 
**locking_account_id** | **object** |  | [optional] 
**parent_state** | **str** |  | [optional] 
**transitions** | **object** |  | [optional] 
**applies_to** | **str** |  | [optional] 
**autoexpand** | **bool** |  | [optional] 
**beta** | **bool** |  | [optional] 
**description** | **object** |  | [optional] 
**display_name** | **object** |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.feature_flag import FeatureFlag

# TODO update the JSON string below
json = "{}"
# create an instance of FeatureFlag from a JSON string
feature_flag_instance = FeatureFlag.from_json(json)
# print the JSON string representation of the object
print(FeatureFlag.to_json())

# convert the object into a dict
feature_flag_dict = feature_flag_instance.to_dict()
# create an instance of FeatureFlag from a dict
feature_flag_from_dict = FeatureFlag.from_dict(feature_flag_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


