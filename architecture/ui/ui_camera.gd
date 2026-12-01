class_name UICamera extends Camera2D
## I can't put the shutter here because drawing here draws in the real world, not just the UI view of it... unless I look into camera level things. 

## TODO: camera shutter when changing locations
@onready var camera_iris: CameraIris = %CameraIris
@onready var hide_while_transitioning: Node2D = %HideWhileTransitioning

func move_to(pos: Vector2) -> void: 
	if pos == position: ## no change needed
		return
	prints("A", pos, Time.get_ticks_usec())
	hide_while_transitioning.hide()
	if !_is_active():
		prints("B0", pos, Time.get_ticks_usec())
		set_enabled(true)
		camera_iris.close(true)
		prints("B1", pos, Time.get_ticks_usec())
		#position = pos
		#camera_iris.open()
	else:
		prints("C0", pos, Time.get_ticks_usec())
		camera_iris.close()
		await camera_iris.full_closed
		prints("C1", pos, Time.get_ticks_usec())
	position = pos
	camera_iris.open()
	await camera_iris.full_open
	hide_while_transitioning.show()

func deactivat() -> void:
	set_enabled(false)
	camera_iris.close(true)

func _is_active() -> bool: return enabled
