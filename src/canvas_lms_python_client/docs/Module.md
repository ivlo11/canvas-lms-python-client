# Module



## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **int** | the unique identifier for the module | [optional] 
**workflow_state** | **str** | the state of the module: &#39;active&#39;, &#39;deleted&#39; | [optional] 
**position** | **int** | the position of this module in the course (1-based) | [optional] 
**name** | **str** | the name of this module | [optional] 
**unlock_at** | **datetime** | (Optional) the date this module will unlock | [optional] 
**require_sequential_progress** | **bool** | Whether module items must be unlocked in order | [optional] 
**requirement_type** | **str** | Whether module requires all required items or one required item to be considered complete (one of &#39;all&#39; or &#39;one&#39;) | [optional] 
**prerequisite_module_ids** | **List[int]** | IDs of Modules that must be completed before this one is unlocked | [optional] 
**items_count** | **int** | The number of items in the module | [optional] 
**items_url** | **str** | The API URL to retrive this module&#39;s items | [optional] 
**items** | [**List[ModuleItem]**](ModuleItem.md) | The contents of this module, as an array of Module Items. (Present only if requested via include[]&#x3D;items AND the module is not deemed too large by Canvas.) | [optional] 
**state** | **str** | The state of this Module for the calling user one of &#39;locked&#39;, &#39;unlocked&#39;, &#39;started&#39;, &#39;completed&#39; (Optional; present only if the caller is a student or if the optional parameter &#39;student_id&#39; is included) | [optional] 
**completed_at** | **datetime** | the date the calling user completed the module (Optional; present only if the caller is a student or if the optional parameter &#39;student_id&#39; is included) | [optional] 
**publish_final_grade** | **bool** | if the student&#39;s final grade for the course should be published to the SIS upon completion of this module | [optional] 
**published** | **bool** | (Optional) Whether this module is published. This field is present only if the caller has permission to view unpublished modules. | [optional] 
**estimated_duration** | **str** |  | [optional] 
**requirement_count** | **int** |  | [optional] 
**publish_warning** | **bool** |  | [optional] 
**publish_warning_items** | **List[object]** |  | [optional] 
**relock_warning** | **bool** |  | [optional] 
**unpublish_warning** | **bool** |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.module import Module

# TODO update the JSON string below
json = "{}"
# create an instance of Module from a JSON string
module_instance = Module.from_json(json)
# print the JSON string representation of the object
print(Module.to_json())

# convert the object into a dict
module_dict = module_instance.to_dict()
# create an instance of Module from a dict
module_from_dict = Module.from_dict(module_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


