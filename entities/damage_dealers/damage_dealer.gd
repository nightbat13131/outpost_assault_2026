class_name DamageDealer extends Node2D
# projectile: bullet, misslie
# Instant: lightning
# AOE : explotion 

@export var _target_detection_area : Area2D

var _damage : float
#var _start_location : Vector2
var _end_glob_location : Vector2
var _target_object : Object

var _speed : float = 0.0

# -INF live forever 
var _lifespan : float = -INF : set = _set_lifespan
## -1 = infinate 
var _effected_countdown  : int = 1
var _is_dead := false

func _ready() -> void:
	if _target_detection_area:
		_target_detection_area.body_entered.connect(_try_damage)
		_target_detection_area.area_entered.connect(_try_damage)

func set_collision_mask(collision_mask: int) -> void:
	if _target_detection_area:
		_target_detection_area.set_collision_mask(collision_mask)

func _try_damage(node: Node2D) -> void:
	## ideally collition masks should keep from hitting the wrong objects
	if node.has_method("take_damage"):
		if _effected_countdown != 0: ## -1 is infinate, positive is an enforced limit
			node.take_damage(_damage)
			_effected_countdown -= 1
			_die()

func _physics_process(delta: float) -> void:
	if _is_dead:
		return
	if _lifespan >=0:
		delta *= GameSpeed.get_delta_mod()
		if delta > 0.0:
			_lifespan -= delta
			if _speed > 0.0:
				_move(delta)

func _set_lifespan(seconds: float) -> void:
	_lifespan = seconds
	if _lifespan <= 0:
		_die()

func _get_velocity() -> Vector2: return Vector2.RIGHT.rotated(global_rotation) * _speed

func _move(moded_delta: float) -> void: global_position += (_get_velocity() * moded_delta)

func set_damage(damage: float) -> void: _damage = damage

func set_target(target: Object) -> void: _target_object = target

func setup_location(start_global_position: Vector2, end_global:= Vector2.ZERO) -> void:
	global_position = start_global_position
	_end_glob_location = end_global

func set_target_limit(count: int) -> void: _effected_countdown = count

func set_speed( speed : float) -> void: _speed = speed

func set_lifespan(max_seconds : float) -> void: _lifespan = max_seconds

func _death_effect() -> bool: 
	await get_tree().create_timer(1.0).timeout
	return true

func _die() -> void:
	## TODO: death animatipm
	if _target_detection_area:
		_target_detection_area.set_monitoring.call_deferred(false)
	_is_dead = true
	await _death_effect()
	queue_free()
