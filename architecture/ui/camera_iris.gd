@tool
class_name CameraIris extends Node2D

signal full_closed
signal full_open

const FULL_DURATION := .25

@export_range(0.0, 1.0, 0.05) var _openness := 1.0 : set = _set_openness
var _size := Vector2.ONE

var _tween : Tween

func _ready() -> void:
	_size = get_viewport_rect().size

func is_closed() -> bool: return _openness <= 0.0

#func is_open() -> bool: return _closedness < 1.0

func close(instant := false) -> void:
	if instant:
		_set_openness.call_deferred(0.0)
		return
	__tween_to(0.0)

func open() -> void: 
	__tween_to(1.0)

func __tween_to(value: float) -> void:
	var _duration := FULL_DURATION
	if _tween:
		if _tween.is_valid():
			_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_openness, _openness, value, _duration)

func _set_openness(value: float) -> void: 
	_openness = clampf(value, 0.0, 1.0)
	if _openness <= 0.0:
		full_closed.emit()
	elif _openness >= 1.0:
		full_open.emit()
	queue_redraw()


func _draw() -> void:
	var slices := 12
	var outer = get_hex(_size.x, slices)
	var inner = get_hex(_size.x * _openness, slices)
	
	var colors = [Utilities.COLOR_CAMERA_IRIS_0, Utilities.COLOR_CAMERA_IRIS_1]

	for index in outer.size():
		draw_polygon(
			[
				outer[index], outer[index-1%(outer.size())], 
				inner[index], inner[(index+1)%(outer.size())]
				],
			[colors[index%colors.size()]]
		)
		
	#draw_circle(Vector2.ZERO, _size.x * _closedness, Color.BLACK)

func get_hex(radius: float, slices := 6, extra: bool = false) -> Array:
	var points = []
	var radian_slice = TAU/slices
	var radian = 0.0
	for index in range(slices):
		points.append(
			Vector2(
				cos(radian) * radius, 
				sin(radian) * radius
			)
		)
		radian += radian_slice
	if extra:
		points.append(points[0])
	return points
	
