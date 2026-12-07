class_name SaveSlotSettings extends SaveSlot

const SETTING_TEXT_CHARACTER_SPEED = &"text_chatacter_speed"

func get_text_character_speed() -> float: return _save_data.get(SETTING_TEXT_CHARACTER_SPEED, 50.0)

func set_text_character_speed(value: float) -> void: 
	_save_data.set(SETTING_TEXT_CHARACTER_SPEED, value )
	emit_changed()
