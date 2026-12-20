class_name Shooter extends Node2D

const EVENT_NO_TARGET = "no_target"
const EVENT_HAS_TARGET = "has_target"
const EVENT_DIE = "die"
const EVENT_JUST_SHOT = "just_shoot"
const EVENT_HAS_AMMO = "clip_ready"

var _damage_dealer_info : DamageDealerInfo : set = set_damage_dealer_info, get = get_damage_dealer_info

@export var _muzzle_order := ShooterMuzzles.MuzzleOrder.SINGLE

@export_group("Rotation", "_rotation")
@export var _limit_roation := false
## Gets sent to Radar Shape?
@export var _rotation_limit_deg := 45.0 : set = set_rotation_limit
## How quickly turns to face target
@export var _rotation_speed_deg_sec := 45
var _default_rotation_glob := 0.0
## Primarily for towers
var _use_default_roation_glob := false
## Primarly for moving units 
var _use_default_roation_parent_forward := false


var _reload_info : ReloadInfo : set = set_reload_info
var _radar_shape : RadarShapeInfo : set = set_radar_shape, get = get_radar_shape
@onready var _radar_sensor: RadarSensor = %RadarSensor
@export var _aiming_sights: AimingSights 
@export var _muzzles: ShooterMuzzles
@onready var _state_machine: StateChart = %ShooterStateChart

func _ready() -> void:
	_state_machine.propagate_call("set_shooter", [self])
	_state_machine.propagate_call("set_radar_sensor", [_radar_sensor])
	_radar_sensor.set_shooter.call_deferred(self)

func set_damage_dealer_info(info: DamageDealerInfo) -> void: _damage_dealer_info = info

func get_damage_dealer_info() -> DamageDealerInfo: return _damage_dealer_info

func set_radar_shape(shape_info: RadarShapeInfo) -> void: 
	_radar_shape = shape_info
	_radar_sensor.set_radar_shape_info(shape_info)
	if _aiming_sights:
		_aiming_sights.set_radar_shape(shape_info)
	if _limit_roation:
		## TODO: consider the connection between limiting rotation and radar shape
		_radar_shape._arch_degrees = _rotation_limit_deg

func set_reload_info(reload_info: ReloadInfo) -> void:
	_reload_info = reload_info
	_reload_info.state_update.connect(send_event)

func set_targetting_masks(layers: Array[RadarSensor.CollisionLayer], flag := true) -> void:
	for layer in layers:
		if _radar_sensor:
			_radar_sensor.set_collision_mask_value(layer, flag)
		if _aiming_sights:
			_aiming_sights.set_collision_mask_value(layer, flag)

func set_rotation_limit(degree: float) -> void: _rotation_limit_deg = degree

func get_default_rotation() -> Vector2: 
	var radian = randf() * TAU
	if _use_default_roation_glob:
		radian = _default_rotation_glob
	if _use_default_roation_parent_forward:
		var parent = get_parent() as Node2D
		if parent:
			radian = parent.global_rotation
	return Vector2.from_angle(radian)

func configure_default_rotation(glob_degree: float, default_global_on : bool, parent_forward_on: bool, instant_rotation: bool) -> void:
	_default_rotation_glob = glob_degree
	_use_default_roation_glob = default_global_on
	_use_default_roation_parent_forward = parent_forward_on
	if instant_rotation :
		update_rotation(_default_rotation_glob)

func send_event(event: String) -> void:
	if _state_machine:
		_state_machine.send_event(event)
	else:
		push_warning("shooter no state machine")

#region Overwrite to apply Upgrads

func get_rotation_speed_radian() -> float: return deg_to_rad(_rotation_speed_deg_sec)

func get_damage_amount() -> float: 
	if get_damage_dealer_info():
		return get_damage_dealer_info().get_damage()
	return 1.0

func get_projectile_speed() -> float: 
	if get_damage_dealer_info():
		return get_damage_dealer_info().get_speed()
	return 100.0

func get_projectile_spread_radian() -> float: 
	if get_damage_dealer_info():
		return get_damage_dealer_info().get_projectile_spread_radian()
	return randf_range(-1.0, 1.0)

#endregion

func get_radar_shape() -> RadarShapeInfo: return _radar_shape

func get_radar_sensor() -> RadarSensor: return _radar_sensor

func get_reload_info() -> ReloadInfo: return _reload_info

#region StateSupport

## Called by the State Machine
func state_process(modded_delta: float) -> void:
	if _reload_info:
		_reload_info.process(modded_delta)

## Called by the State Machine
func turn_towards(delta_moded: float, target_global_pos: Vector2) -> void:
	## TODO: consider rotational acceloration
	var target_global_angle = global_position.angle_to_point(target_global_pos)
	## lerp_angle slows down when getting close to target
	## otherwise this does point AT the correct location 
	#rotation = lerp_angle(rotation, target_angle, get_rotation_speed_radian() * delta_moded)
	var delta_radian : float = Utilities.delta_radian(global_rotation, target_global_angle)
	if is_equal_approx(delta_radian, 0.0):
		return # no rotation needed
	#print(get_rotation_speed_radian())
	var max_radian_swing = get_rotation_speed_radian() * delta_moded
	if delta_radian < 0.0:
		max_radian_swing *= -1
	max_radian_swing = clampf(max_radian_swing, abs(delta_radian) *-1, abs(delta_radian))
	var next_rotation = global_rotation + max_radian_swing
	#prints(global_rotation, rotation, global_rotation - rotation, get_parent().rotation)
	#global_rotation = next_rotation
	update_rotation(next_rotation - get_parent().rotation)

## Called by the State Machine
func turn_towards_default(delta_moded: float) -> void:
	
	if ! (_use_default_roation_parent_forward or _use_default_roation_glob):
		return
	assert(_use_default_roation_glob or _use_default_roation_parent_forward)
	
	var target_direction := get_default_rotation() * 100
	"""
	var target_point := Vector2.INF
	if _use_default_roation_parent_forward:
		var parent = get_parent() as Node2D
		if parent:
			target_point = parent.get_global_position()
			target_point += Vector2.from_angle(parent.global_rotation).normalized()
	elif _use_default_roation_glob:
		target_point = to_global( Vector2.from_angle( _default_rotation_glob - rotation) *100 ) 
	turn_towards(delta_moded, target_point)
	"""
	turn_towards( delta_moded, global_position + target_direction)

## use as a "set_rotation" so that limits on rotation can be maintained
func update_rotation(radian: float) -> void:
	if abs(radian) > PI:
		#prints(radian, fmod(radian, TAU), radian + TAU)
		## stops wierd studdering when the cirlce is being looped mathmaticly
		if radian < 0:
			radian += TAU
		else :
			radian -= TAU
	if _limit_roation:
		radian = clampf(
			radian, 
			 deg_to_rad( _rotation_limit_deg *-1),
			deg_to_rad(_rotation_limit_deg)
		)
	rotation = radian

## Called by the State Machine when reload says can shoot
func try_shoot(_target : Node2D = null) -> void:
	if _is_aim_colliding():
		_shoot(_target)

#endregion

func _shoot(_target : Node2D = null) -> void:
	if get_damage_dealer_info() == null:
		push_error("no damage dealer information shoot with")
		return
	var damage_dealer : DamageDealer 
	var shot_count := 0
	for each_position in get_muzzle_locations(_target):
		damage_dealer = _get_damage_dealer(each_position, _target)
		if TowerHolder.add_damage_dealer(damage_dealer):
			shot_count += 1
		else:
			push_warning("no home for projetile to get added to")
			add_child(damage_dealer)
	get_reload_info().shots_fired(shot_count)

func _get_damage_dealer(starting_location : Vector2, _target : Object) -> DamageDealer:
	var damage_dealer : DamageDealer = get_damage_dealer_info().get_damage_dealer()
	if damage_dealer == null:
		push_warning("failed to load a damage_dealer")
	else:
		damage_dealer.setup_location(starting_location)
		damage_dealer.set_global_rotation(global_rotation + get_projectile_spread_radian())
		damage_dealer.set_speed(get_projectile_speed())
		damage_dealer.set_damage(get_damage_amount())
		damage_dealer.set_lifespan(_get_farthest_range() * get_projectile_speed())
		damage_dealer.set_collision_mask(_radar_sensor.get_collision_mask())
		damage_dealer.set_target_limit(get_damage_dealer_info().get_max_impact_count())
	return damage_dealer

func _is_aim_colliding() -> bool: 
	if _aiming_sights:
		return _aiming_sights.is_colliding()
	return true

func get_muzzle_locations(_target : Object = null) -> Array[Vector2]: 
	if _muzzles:
		return _muzzles.get_muzzle_locations(_muzzle_order)
	return [global_position]

func die() -> void:
	if get_reload_info():
		get_reload_info().die()
	_radar_sensor.die()
	send_event(EVENT_DIE)

func _get_farthest_range() -> float: return _radar_shape.get_outer_radius()

func set_parent_hovered(is_hover: bool ) -> void: _radar_sensor.set_parent_hovered(is_hover)

func set_parent_selected(is_selected: bool) -> void: _radar_sensor.set_parent_selected(is_selected)
