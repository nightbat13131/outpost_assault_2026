class_name Settings extends Control

static var _instance : Settings

func _init() -> void:
	_instance = self
	tree_exiting.connect(_on_tree_exiting)

func _on_tree_exiting() -> void:
	_instance = null

static func has_instance() -> bool: return _instance != null

static func get_instance() -> Settings: return _instance

func _get_show_character_speed() -> float: return 50.0

## Text chatacters per second 
static func get_show_character_speed() -> float: 
	if has_instance():
		return get_instance()._get_show_character_speed()
	return 50.0
