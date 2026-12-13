# ContextModuleItemsSelectMasteryPathResponse


## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**assignments** | [**List[Assignment]**](Assignment.md) |  | [optional] 
**items** | [**List[ModuleItem]**](ModuleItem.md) |  | [optional] 
**meta** | **object** |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.context_module_items_select_mastery_path_response import ContextModuleItemsSelectMasteryPathResponse

# TODO update the JSON string below
json = "{}"
# create an instance of ContextModuleItemsSelectMasteryPathResponse from a JSON string
context_module_items_select_mastery_path_response_instance = ContextModuleItemsSelectMasteryPathResponse.from_json(json)
# print the JSON string representation of the object
print(ContextModuleItemsSelectMasteryPathResponse.to_json())

# convert the object into a dict
context_module_items_select_mastery_path_response_dict = context_module_items_select_mastery_path_response_instance.to_dict()
# create an instance of ContextModuleItemsSelectMasteryPathResponse from a dict
context_module_items_select_mastery_path_response_from_dict = ContextModuleItemsSelectMasteryPathResponse.from_dict(context_module_items_select_mastery_path_response_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


