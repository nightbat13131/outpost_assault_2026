@icon ("res://addons/at-icons/node/floppy_disk.svg")
@abstract
class_name SaveSlot extends Resource

var _save_data : Dictionary = {}

func to_save_string() -> String: return JSON.stringify(to_dict())

func to_dict() -> Dictionary: return _save_data

func load_from_string(text: String) -> void:
	var _data = JSON.parse_string(text) 
	if _data is Dictionary:
		_save_data = _data
		print(_save_data)
	else:
		push_warning("load_from_string failed to parse into Dictionary: ", text)
