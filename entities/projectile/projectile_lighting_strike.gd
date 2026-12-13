class_name Projectile_LightningStrike extends Projectile

@export var collision_shape_2d: CollisionShape2D
@export var sprite_2d: Sprite2D
@onready var lightning_visual: LightningVisual = $LightningVisual
const LIFE_LIMIT = 0.25

func _ready() -> void:
	super._ready()
	lightning_visual.set_global_target(_target.global_position)
	if collision_shape_2d:
		collision_shape_2d.global_position = _target.global_position
	if sprite_2d:
		sprite_2d.global_position = _target.global_position

func _process(_delta: float) -> void: lightning_visual.recalculate()

func _move(_moded_delta: float) -> void: pass

func setup(start_global_position: Vector2, _rotation_: float, _speed: float, damage: float, _max_distance: float, collition_mask: int, max_impact_count: int = 1, target: Node2D = null,) -> void:
	super.setup(start_global_position, 0.0, 0.0, damage, _max_distance, collition_mask, max_impact_count, target)
	_set_time_remaining(LIFE_LIMIT)

func _die() -> void:
	set_monitoring.call_deferred(false)
	#set_physics_process(false) # keeps it from  running _pysicas process
	if _time_remaining <= 0.0:
		queue_free()
