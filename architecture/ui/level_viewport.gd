class_name LevelViewport extends SubViewport

var _sub_viewport_container: SubViewportContainer

func _ready() -> void:
	if get_parent() is SubViewportContainer:
		# Fixing this anit-practive would just move this code up one level
		_sub_viewport_container = get_parent()
	else:
		push_error("LevelViewport has a non SubViewportContainer parent")

func add_level(level: Level) -> void:
	for old in get_children():
		old.queue_free()
	add_child(level)
	var level_info = level.get_level_info()
	if !level_info:
		push_error("Level loaded without a Level info")
		return
	set_physics_object_picking(false) # otherwise mouse scrolling not recognized in viewport

func deactivate() -> void:
	Level.request_close()
	for old in get_children():
		if !old is Level:
			push_warning("LevelViewport has a non-level child ", old)

func configure_for_3d() -> void: set_physics_object_picking(true) # mouse recognized with 3d area & body, but scrolling and other mouse clicks don't get picked up by GUIDE. 

func _unhandled_input(event: InputEvent) -> void:
	## overcomes the viewport seemily blocking mouse movement problems I was having for 3D and suddnely 2D..
	GUIDE.inject_input(event)
