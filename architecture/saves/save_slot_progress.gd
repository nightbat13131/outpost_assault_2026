class_name SaveSlotProgress extends SaveSlot

signal request_save

func _request_save() -> void: request_save.emit()

const ARRAY_COMPLETED_LEVELS = &"list_of_completed_levels"

func is_level_completed(id: LevelInfo.SaveFile_LevelID) -> bool:
	return _get_completed_levels().has(id)

func _get_completed_levels() -> Array[int]:
	var out : Array[int]
	for each: int in _save_data.get(ARRAY_COMPLETED_LEVELS, []): ## allows typing of the array
		out.append(each)
	return out

func add_level_to_completed(id: LevelInfo.SaveFile_LevelID) -> void:
	if !_save_data.has(ARRAY_COMPLETED_LEVELS):
		_save_data.set(ARRAY_COMPLETED_LEVELS, [])
	for each_complete in _get_completed_levels(): 
		if each_complete == id:
			return
	_save_data[ARRAY_COMPLETED_LEVELS].append(id)
