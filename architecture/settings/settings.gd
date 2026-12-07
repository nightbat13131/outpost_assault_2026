class_name Settings extends Control

static var _instance : Settings

var _save_slot: SaveSlotSettings = null: get = _get_save_data, set = _set_save_data

@export var text_speed: HSlider

func _init() -> void:
	_instance = self
	tree_exiting.connect(_on_tree_exiting)

func _on_tree_exiting() -> void:
	_instance = null

func _ready() -> void:
	if text_speed:
		text_speed.value_changed.connect(_on_change_text_speed)
	_fetch_save_data()

func _fetch_save_data() -> void:
	while !SaveManager.is_settings_ready():
		await get_tree().physics_frame
		print("a")
	_set_save_data(SaveManager.get_save_slot_settings())

func _set_save_data(info: SaveSlotSettings) -> void:
	_save_slot = info
	if text_speed:
		text_speed.set_value_no_signal(_save_slot.get_text_character_speed())

func _get_save_data() -> SaveSlotSettings: 
	if _save_slot == null:
		_save_slot = SaveManager.get_save_slot_settings()
	return _save_slot

func _on_change_text_speed(value: float) -> void: _get_save_data().set_text_character_speed(value)

func _get_show_character_speed() -> float: return _get_save_data().get_text_character_speed()

## Text chatacters per second 
static func get_show_character_speed() -> float: 
	if has_instance():
		return get_instance()._get_show_character_speed()
	return 50.0



static func has_instance() -> bool: return _instance != null

static func get_instance() -> Settings: return _instance
