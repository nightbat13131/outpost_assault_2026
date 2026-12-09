class_name SaveSlotSettings extends SaveSlot

const SETTING_TEXT_CHARACTER_SPEED = &"text_chatacter_speed"

const SETTINGS_TEXT_AUTO_ADVANCE_ON = &"text_auto_advance_on"

func get_text_character_speed() -> float: return _save_data.get(SETTING_TEXT_CHARACTER_SPEED, 50.0)

func set_text_character_speed(value: float) -> void: 
	_save_data.set(SETTING_TEXT_CHARACTER_SPEED, value )
	emit_changed()

func get_text_auto_advance_on() -> bool: return _save_data.get(SETTINGS_TEXT_AUTO_ADVANCE_ON, true)

func set_text_auto_advance_on(value: bool) -> void: 
	_save_data.set(SETTINGS_TEXT_AUTO_ADVANCE_ON, value )
	emit_changed()
