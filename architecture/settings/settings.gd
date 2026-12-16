class_name Settings extends Control

static var _instance : Settings

var _save_slot: SaveSlotSettings = null: get = _get_save_data, set = _set_save_data

@export var text_speed: HSlider
@export var auto_advance_text: CheckBox
@onready var screen_shake: HSlider = %ScreenShake

func _init() -> void:
	_instance = self
	tree_exiting.connect(_on_tree_exiting)

func _on_tree_exiting() -> void:
	if _instance == self:
		_instance = null

func _ready() -> void:
	if text_speed:
		text_speed.value_changed.connect(_on_change_text_speed)
	if auto_advance_text: 
		auto_advance_text.toggled.connect(_on_toggle_auto_advance_text)
	if screen_shake:
		pass
	_fetch_save_data()

func _fetch_save_data() -> void:
	while !SaveManager.is_settings_ready():
		await get_tree().physics_frame
		print("_fetch_save_data") ## not sure if this will ever get called
	_set_save_data(SaveManager.get_save_slot_settings())

func _set_save_data(info: SaveSlotSettings) -> void:
	_save_slot = info
	if text_speed:
		text_speed.set_value_no_signal(_save_slot.get_text_character_speed())
	if auto_advance_text:
		auto_advance_text.set_pressed_no_signal(_save_slot.get_text_auto_advance_on())
	if screen_shake:
		screen_shake.set_value_no_signal(_save_slot.get_screen_shake_intensity())

func _get_save_data() -> SaveSlotSettings: 
	if _save_slot == null:
		_save_slot = SaveManager.get_save_slot_settings()
	return _save_slot

#region Screen Shake

static func get_screen_shake_intensity() -> float :
	if has_instance():
		return get_instance()._get_screen_shake_intensity()
	return 1.0

func _get_screen_shake_intensity() -> float : return _get_save_data().get_screen_shake_intensity()

func _on_screen_shake_value_changed(value: float) -> void: _get_save_data().set_screen_shake_intensity(value)

#endregion

#region Text Auto Advance

static func get_text_auto_advance_on() -> bool:
	if has_instance():
		return get_instance()._get_text_auto_advance_on()
	return true

func _get_text_auto_advance_on() -> bool: return _get_save_data().get_text_auto_advance_on()

func _on_toggle_auto_advance_text(toggle_on: bool) -> void: _get_save_data().set_text_auto_advance_on(toggle_on)

#endregion

#region Text Speed

static func get_show_character_speed() -> float: 
	if has_instance():
		return get_instance()._get_show_character_speed()
	return 50.0

func _get_show_character_speed() -> float: return _get_save_data().get_text_character_speed()

func _on_change_text_speed(value: float) -> void: _get_save_data().set_text_character_speed(value)

#endregion

static func has_instance() -> bool: return _instance != null

static func get_instance() -> Settings: return _instance
