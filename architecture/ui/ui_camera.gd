class_name UICamera extends Camera2D

@onready var camera_iris: CameraIris = %CameraIris
@onready var hide_while_transitioning: Node2D = %HideWhileTransitioning

func move_to(pos: Vector2) -> void: 
	hide_while_transitioning.hide()
	if !_is_active():
		set_enabled(true)
		camera_iris.close(true)
	else:
		if pos == position: ## no change needed
			hide_while_transitioning.show()
			return
		camera_iris.close()
		await camera_iris.full_closed
	position = pos
	camera_iris.open()
	await camera_iris.full_open
	hide_while_transitioning.show()

func deactivat() -> void:
	set_enabled(false)
	camera_iris.close(true)

func _is_active() -> bool: return enabled
