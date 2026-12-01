class_name DisplaySelected_SubViewport extends SubViewport

@export var world_source : SubViewport
@onready var camera_2d: UICamera = %Camera2D

func _ready() -> void:
	_no_display() 
	if world_source:
		world_2d = world_source.world_2d# get_tree().root.get_world_2d()
		world_3d = world_source.world_3d

func set_camera_focus(info: DisplayHelper) -> void:
	if info:
		_set_camera_focus(info.get_camera_position2d())
	else:
		_no_display()

func _no_display() -> void:
	camera_2d.deactivat()
	get_parent().hide()

func _set_camera_focus(cam_position: Vector2) -> void:
	if cam_position == DisplayHelper.DEFAULT_POS_2D:
		_no_display()
	else: 
		camera_2d.move_to(cam_position)
		get_parent().show()

func get_camera_pos() -> Vector2: return camera_2d.position
