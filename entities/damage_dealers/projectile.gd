class_name Projectile extends Area2D

const LIFE_VS_RANGE : float = 1.0 ## because the muzzle is beyond the center, 100% still fices a bullet that goes a little beyond normal range

var _max_impact_count := 1
var _damage: float
var _velocity: Vector2
var _target: Node2D  ## used by homing missiles?
var _time_remaining := 10.0: set = _set_time_remaining

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	delta *= GameSpeed.get_delta_mod()
	if delta > 0.0:
		_time_remaining -= delta
		_move(delta)

func _move(moded_delta: float) -> void: global_position += (_velocity * moded_delta)

func setup(start_global_position: Vector2, rotation_: float, speed: float, damage: float, max_distance: float, collition_mask: int, max_impact_count: int = 1, target: Node2D = null,) -> void:
	global_position = start_global_position
	_max_impact_count = max_impact_count
	rotation = rotation_
	_damage = damage
	_target = target
	_set_time_remaining((max_distance / speed) * LIFE_VS_RANGE)
	set_collision_mask(collition_mask)
	_velocity = Vector2.RIGHT.rotated(rotation) * speed # .RIGHT because that's the direction before rotation

func _set_time_remaining(time: float) -> void:
	_time_remaining = time
	if _time_remaining <= 0:
		_die()

func _try_damage(node: Node2D) -> void:
	## ideally collition masks will keep from hitting the wrong objects
	if node.has_method("take_damage"):
		if _max_impact_count != 0: ## -1 is infinate, positive is an enforced limit
			node.take_damage(_damage)
			_max_impact_count -= 1
			_die()

func _on_body_entered(body: Node2D) -> void: _try_damage(body)

func _on_area_entered(area: Node2D) -> void: 
	_try_damage(area)

func _die() -> void:
	## TODO: small explotion ?
	set_monitoring.call_deferred(false)
	queue_free()
