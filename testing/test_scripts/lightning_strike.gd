@tool
extends Node2D

const LINE_WIDTH := 1.0
@export var _line: Line2D

@export_range(2.0,10.0, 1.0) var _segments := 2: 
	set(value):
		queue_redraw()
		_refresh_line()
		_segments = value

@export var _distance := 50.0:
	set(value):
		queue_redraw()
		_refresh_line()
		_distance = value

@export_range(-360.0, 360.0, 5.0) var _angle := 90.0:
	set(value):
		queue_redraw()
		_refresh_line()
		_angle = value

@export_range(0.0,1.0, .05) var _segment_overlap := .25:
	set(value):
		queue_redraw()
		_refresh_line()
		_segment_overlap = value

@export_range(0.0, 45.0, .05) var _arch := .25:
	set(value):
		queue_redraw()
		_refresh_line()
		_arch = value


func _refresh_line() -> void:
	if !_line:
		return
	_line.clear_points()
	_line.add_point(Vector2.ZERO)
	
	var color: Color
	var _radius := 0.0
	var _segment_distance := _distance / _segments
	var _overlap := _segment_distance * _segment_overlap * .5
	var _centers : Array[Vector2] = []
	var _point : Vector2
	for index in range(_segments-1) :
		_centers.append(
			Vector2.from_angle(deg_to_rad(_angle)) * _segment_distance * index
		)
	
	for _center: Vector2 in _centers: 
		color = Utilities.get_random_color()
		draw_circle(_center, _distance, color, false, LINE_WIDTH)
		#_line.add_point(_center)
		for mod in [_overlap , _overlap * -1]:
			_radius = _segment_distance + mod
			
			_point = _center + Vector2.from_angle( deg_to_rad( _angle + (_arch * sign(mod) * (randf() * .5)) ) ) * _radius
			draw_line(_center, _point, color, LINE_WIDTH)
			
			draw_circle(_center, _radius, color, false, LINE_WIDTH)
			
			_line.add_point( _point)
			
	
	_line.add_point( Vector2.from_angle(deg_to_rad(_angle))*_distance)	



func _draw() -> void:
	#_refresh_line() 
	if !_line:
		return
	
	_line.clear_points()
	_line.add_point(Vector2.ZERO)
	
	var color: Color
	var _radius := 0.0
	var _segment_distance := _distance / _segments
	var _overlap := _segment_distance * _segment_overlap * .5
	var _centers : Array[Vector2] = []
	var _point : Vector2
	for index in range(_segments-1) :
		_centers.append(
			Vector2.from_angle(deg_to_rad(_angle)) * _segment_distance * index
		)
	
	for _center: Vector2 in _centers: 
		color = Utilities.get_random_color()
		draw_circle(_center, _distance, color, false, LINE_WIDTH)
		#_line.add_point(_center)
		for mod in [_overlap , _overlap * -1]:
			_radius = _segment_distance + mod
			
			_point = _center + Vector2.from_angle( deg_to_rad( _angle + (_arch * sign(mod) * (randf() * .5)) ) ) * _radius
			draw_line(_center, _point, color, LINE_WIDTH)
			
			draw_circle(_center, _radius, color, false, LINE_WIDTH)
			
			_line.add_point( _point)
			
	
	_line.add_point( Vector2.from_angle(deg_to_rad(_angle))*_distance)


func _draw_1() -> void:
	_refresh_line() 
	var color: Color
	var _radius := 0.0
	var _segment_distance := _distance / _segments
	var _overlap := _segment_distance * _segment_overlap * .5
	var _centers : Array[Vector2] = []
	
	
	for index in range(_segments-1) :
		_centers.append(
			Vector2.from_angle(deg_to_rad(_angle)) * _segment_distance * index
		)
	
	for _center: Vector2 in _centers: 
		color = Utilities.get_random_color()
		draw_circle(_center, _distance, color, false, LINE_WIDTH)
		for mod in [_overlap *-1, _overlap]:
			_radius = _segment_distance + mod
			draw_circle(_center, _radius, color, false, LINE_WIDTH)

func _draw_0() -> void:
	
	var color: Color
	var _radius := 0.0
	for _center: Vector2 in [Vector2.ZERO, Vector2.from_angle(deg_to_rad(_angle))*_distance]: 
		color = Utilities.get_random_color()
		draw_circle(_center, _distance, color, false, LINE_WIDTH)
		for _count in range(1, _segments ):
			_radius = (_distance / _segments) * _count
			draw_circle(_center, _radius, color, false, LINE_WIDTH)
			for _radius_ in [_radius * (1.0-_segment_overlap), _radius * (1.0+_segment_overlap)]:
				draw_circle(_center, _radius_, color, false, LINE_WIDTH)
	
