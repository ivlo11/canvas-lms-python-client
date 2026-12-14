# ModuleItem



## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **int** | the unique identifier for the module item | [optional] 
**module_id** | **int** | the id of the Module this item appears in | [optional] 
**position** | **int** | the position of this item in the module (1-based) | [optional] 
**title** | **str** | the title of this item | [optional] 
**indent** | **int** | 0-based indent level; module items may be indented to show a hierarchy | [optional] 
**type** | **str** | the type of object referred to one of &#39;File&#39;, &#39;Page&#39;, &#39;Discussion&#39;, &#39;Assignment&#39;, &#39;Quiz&#39;, &#39;SubHeader&#39;, &#39;ExternalUrl&#39;, &#39;ExternalTool&#39; | [optional] 
**content_id** | **int** | the id of the object referred to applies to &#39;File&#39;, &#39;Discussion&#39;, &#39;Assignment&#39;, &#39;Quiz&#39;, &#39;ExternalTool&#39; types | [optional] 
**html_url** | **str** | link to the item in Canvas | [optional] 
**url** | **str** | (Optional) link to the Canvas API object, if applicable | [optional] 
**page_url** | **str** | (only for &#39;Page&#39; type) unique locator for the linked wiki page | [optional] 
**external_url** | **str** | (only for &#39;ExternalUrl&#39; and &#39;ExternalTool&#39; types) external url that the item points to | [optional] 
**new_tab** | **bool** | (only for &#39;ExternalTool&#39; type) whether the external tool opens in a new tab | [optional] 
**completion_requirement** | [**CompletionRequirement**](CompletionRequirement.md) |  | [optional] 
**content_details** | [**ContentDetails**](ContentDetails.md) |  | [optional] 
**published** | **bool** | (Optional) Whether this module item is published. This field is present only if the caller has permission to view unpublished items. | [optional] 
**estimated_duration** | **str** |  | [optional] 
**mastery_paths** | **object** |  | [optional] 
**publish_at** | **object** |  | [optional] 
**quiz_lti** | **bool** |  | [optional] 
**unpublishable** | **bool** |  | [optional] 
**created** | [**List[ModuleItem]**](ModuleItem.md) |  | [optional] 
**errors** | **List[object]** |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.module_item import ModuleItem

# TODO update the JSON string below
json = "{}"
# create an instance of ModuleItem from a JSON string
module_item_instance = ModuleItem.from_json(json)
# print the JSON string representation of the object
print(ModuleItem.to_json())

# convert the object into a dict
module_item_dict = module_item_instance.to_dict()
# create an instance of ModuleItem from a dict
module_item_from_dict = ModuleItem.from_dict(module_item_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


