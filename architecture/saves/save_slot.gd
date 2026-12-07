class_name SaveSlot extends Resource

const SECTION_SETTINGS = &"settings"

const SETTING_TEXT_CHARACTER_SPEED = &"text_chatacter_speed"

var _save_data : Dictionary = {}

func get_text_character_speed() -> float: 
	if _save_data.has(SECTION_SETTINGS):
		if _save_data[SECTION_SETTINGS].has(SETTING_TEXT_CHARACTER_SPEED):
			return _save_data[SECTION_SETTINGS][SETTING_TEXT_CHARACTER_SPEED]
	return 50.0

func set_text_character_speed(value: float) -> void:
	if !_save_data.has(SECTION_SETTINGS):
		_save_data.set(SECTION_SETTINGS, {})
	_save_data[SECTION_SETTINGS].set(SETTING_TEXT_CHARACTER_SPEED, value )

func to_save_string() -> String: return JSON.stringify(to_dict())

func to_dict() -> Dictionary: return _save_data

func load_from_string(text: String) -> void:
	var _data = JSON.parse_string(text) 
	if _data is Dictionary:
		_save_data = _data
		print(_save_data)
	else:
		push_warning("load_from_string failed to parse into Dictionary: ", text)
