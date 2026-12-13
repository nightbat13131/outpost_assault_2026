@tool
class_name LightningVisual extends Line2D

const LINE_WIDTH := 1.0

@export_range(2.0,10.0, 1.0) var _segments := 2: 
	set(value):
		_segments = value
		queue_redraw()
		_refresh_line()

@export var _distance := 50.0:
	set(value):
		_distance = value
		queue_redraw()
		_refresh_line()

@export_range(-360.0, 360.0, 5.0) var _angle := 90.0:
	set(value):
		_angle = value
		queue_redraw()
		_refresh_line()

@export_range(0.0,1.0, .05) var _segment_overlap := .25:
	set(value):
		_segment_overlap = value
		queue_redraw()
		_refresh_line()

@export_range(0.0, 45.0, .05) var _arch := .25:
	set(value):
		_arch = value
		queue_redraw()
		_refresh_line()

func _ready() -> void:
	Utilities.configure_z_index(self, Utilities.ZLayer.LIGHTNING_BOLT)

func set_global_target(glob_position: Vector2) -> void:
	_distance = global_position.distance_to(glob_position)
	_angle = rad_to_deg( global_position.angle_to_point(glob_position) )

func recalculate() -> void: _refresh_line()

func _refresh_line() -> void:
	clear_points()
	add_point(Vector2.ZERO)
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
		for mod in [_overlap , _overlap * -1]:
			_radius = _segment_distance + mod
			_point = _center + Vector2.from_angle( deg_to_rad( _angle + (_arch * sign(mod) * (randf() * .5)) ) ) * _radius
			add_point( _point)
	add_point( Vector2.from_angle(deg_to_rad(_angle))*_distance)	

func _draw() -> void:
	return
	#_refresh_line() 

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
