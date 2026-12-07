extends VBoxContainer

@export var load_text : String

@export var settings: Settings
@export var debug_textspeed: Button
@export var debug_save: Button
@export var debug_load: Button


func _ready() -> void:
	
	if debug_textspeed:
		debug_textspeed.pressed.connect(_debug_textspeed)
	if debug_save:
		debug_save.pressed.connect(_debug_save)
	if debug_load:
		debug_load.pressed.connect(_debug_load)

func _debug_textspeed() -> void: print(Settings.get_show_character_speed())

func _debug_save() -> void:
	if settings:
		print(settings._get_save_slot().to_save_string())

func _debug_load() -> void:
	if settings:
		settings._get_save_slot().load_from_string(load_text)
		#_debug_save()
		settings._set_save_slot(settings._get_save_slot())
