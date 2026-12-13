# CoursePaceModule



## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **int** | the ID of the module | [optional] 
**name** | **str** | the name of the module | [optional] 
**position** | **int** | the position of the module | [optional] 
**items** | [**List[CoursePaceModuleItem]**](CoursePaceModuleItem.md) | list of module items | [optional] 
**context_id** | **int** | the ID of the context for this course pace | [optional] 
**context_type** | **str** | The given context for the course pace, such as &#39;Course&#39;, &#39;Section&#39; or &#39;User&#39;. Not currently returned for a module. | [optional] 
**items_count** | **int** |  | [optional] 
**items_url** | **str** |  | [optional] 
**prerequisite_module_ids** | **List[int]** |  | [optional] 
**publish_final_grade** | **bool** |  | [optional] 
**published** | **bool** |  | [optional] 
**require_sequential_progress** | **bool** |  | [optional] 
**requirement_type** | **str** |  | [optional] 
**unlock_at** | **datetime** |  | [optional] 
**completed_at** | **datetime** |  | [optional] 
**estimated_duration** | **str** |  | [optional] 
**requirement_count** | **int** |  | [optional] 
**state** | **str** |  | [optional] 
**publish_warning** | **bool** |  | [optional] 
**publish_warning_items** | **List[object]** |  | [optional] 
**relock_warning** | **bool** |  | [optional] 
**unpublish_warning** | **bool** |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.course_pace_module import CoursePaceModule

# TODO update the JSON string below
json = "{}"
# create an instance of CoursePaceModule from a JSON string
course_pace_module_instance = CoursePaceModule.from_json(json)
# print the JSON string representation of the object
print(CoursePaceModule.to_json())

# convert the object into a dict
course_pace_module_dict = course_pace_module_instance.to_dict()
# create an instance of CoursePaceModule from a dict
course_pace_module_from_dict = CoursePaceModule.from_dict(course_pace_module_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


