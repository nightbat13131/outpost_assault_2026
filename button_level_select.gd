class_name ButtonLevelSelect extends ButtonEnhanced
# TODO: change state based on unlock conditions
# TODO: enter level button cursors 

const CALLABLE_ACTIVATION = 'refresh'

@export var level_info : LevelInfo


func _ready() -> void:
	super._ready()
	if level_info:
		set_text(level_info.get_level_name())

func _on_pressed() -> void:
	if level_info:
		LevelSelect.request_level(level_info)
	else:
		push_warning("Level Select button has no Level Info")

func refresh() -> void:
	if level_info:
		if level_info.is_level_completed():
			set_modulate(Color.GREEN)
		else: 
			set_modulate(Color.RED)
	else:
		set_modulate(Color.ORANGE)
