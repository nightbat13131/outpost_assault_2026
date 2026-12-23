class_name RadarRadianControler extends Node2D

#@export var _target_foundation : Foundation

@export var _button : ButtonEnhanced

var _old_radian := 1.0
var _used_radian := 0.0
var _in_process_radian := .3

var _is_pressed := false

var _display_info : DisplayHelper : set = apply_information

func _ready() -> void:
	if _button:
		_button.button_down.connect(_on_down)
		_button.button_up.connect(_on_up)
	await get_tree().create_timer(.5).timeout
	_set_foundation(_get_target_foundation())

func apply_information(_info: DisplayHelper) -> void:
	if _info != _display_info:
		if _display_info:
			if _display_info.process_update.is_connected(apply_information.bind(_display_info)):
				_display_info.process_update.disconnect(apply_information.bind(_display_info))
	_display_info = _info
	if _display_info:
		if !_display_info.process_update.is_connected(apply_information.bind(_display_info)):
			_display_info.process_update.connect(apply_information.bind(_display_info))
	_set_foundation(_get_target_foundation())

func _set_foundation(node: Foundation) -> void:
#	_target_foundation = node
	queue_redraw()
	if node:
		if node.uses_facing_radian():
			_old_radian = node.get_facing_radian()
			_set_used_radian(_old_radian)
			show()
			return
	hide()

func _get_target_foundation() -> Foundation: 
	if _display_info:
		var foundation = _display_info.get_parent()
		if foundation is Foundation:
			return foundation
	return null

func _set_used_radian(value: float) -> void:
		_used_radian = snappedf(value, TowerFoundation.FACING_RADIAN_SNAP)
		get_child(0).rotation = _used_radian

func _on_down() -> void:
	_is_pressed = true

func _on_up() -> void:
	_is_pressed = false
	if _get_target_foundation():
		_get_target_foundation().set_facing_radian(_used_radian)
		_old_radian = _used_radian
	queue_redraw()

func _process(_delta: float) -> void:
	if _is_pressed and _get_target_foundation():
		var direction = get_local_mouse_position()
		_in_process_radian = direction.angle()
		_set_used_radian(_in_process_radian)
		queue_redraw()

func _draw() -> void:
	draw_line(Vector2.ZERO, Vector2.from_angle(_old_radian) * 75, Color.GRAY, 15)
	draw_line(Vector2.ZERO, Vector2.from_angle(_in_process_radian) * 45, Color.BLUE, 3)
	if _is_pressed:
		draw_line(Vector2.ZERO, Vector2.from_angle(_used_radian) * 60, Color.BLACK, 10)
