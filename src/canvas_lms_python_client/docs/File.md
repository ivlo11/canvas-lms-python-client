# File



## Properties

Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **int** |  | [optional] 
**folder_id** | **int** |  | [optional] 
**display_name** | **str** |  | [optional] 
**filename** | **str** |  | [optional] 
**content_type** | **str** |  | [optional] 
**url** | **str** |  | [optional] 
**size** | **int** | file size in bytes | [optional] 
**created_at** | **datetime** |  | [optional] 
**updated_at** | **datetime** |  | [optional] 
**unlock_at** | **datetime** |  | [optional] 
**locked** | **bool** |  | [optional] 
**hidden** | **bool** |  | [optional] 
**lock_at** | **datetime** |  | [optional] 
**hidden_for_user** | **bool** |  | [optional] 
**visibility_level** | **str** | Changes who can access the file. Valid options are &#39;inherit&#39; (the default), &#39;course&#39;, &#39;institution&#39;, and &#39;public&#39;. Only valid in course endpoints. | [optional] 
**thumbnail_url** | **str** |  | [optional] 
**modified_at** | **datetime** |  | [optional] 
**mime_class** | **str** | simplified content-type mapping | [optional] 
**media_entry_id** | **str** | identifier for file in third-party transcoding service | [optional] 
**locked_for_user** | **bool** |  | [optional] 
**lock_info** | [**LockInfo**](LockInfo.md) |  | [optional] 
**lock_explanation** | **str** |  | [optional] 
**preview_url** | **str** | optional: url to the document preview. This url is specific to the user making the api call. Only included in submission endpoints. | [optional] 
**category** | **str** |  | [optional] 
**upload_status** | **str** |  | [optional] 
**instfs_uuid** | **object** |  | [optional] 
**usage_rights** | **object** |  | [optional] 
**user** | [**UserDisplay**](UserDisplay.md) |  | [optional] 
**uuid** | **str** |  | [optional] 
**canvadoc_session_url** | **str** |  | [optional] 
**is_master_course_child_content** | **bool** |  | [optional] 
**master_course_restrictions** | **object** |  | [optional] 
**restricted_by_master_course** | **bool** |  | [optional] 
**view** | **bool** |  | [optional] 
**attachment** | **object** |  | [optional] 
**ok** | **bool** |  | [optional] 

## Example

```python
from canvas_lms_python_client.models.file import File

# TODO update the JSON string below
json = "{}"
# create an instance of File from a JSON string
file_instance = File.from_json(json)
# print the JSON string representation of the object
print(File.to_json())

# convert the object into a dict
file_dict = file_instance.to_dict()
# create an instance of File from a dict
file_from_dict = File.from_dict(file_dict)
```
[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


