class_name Shooter_Lightning extends Shooter
## may rotate for cosmetics, but should not rotate for shooting

func turn_towards(_delta_moded: float, _target_global_pos: Vector2) -> void: pass

func turn_towards_default(_delta_moded: float) -> void: pass

## use as a "set_rotation" so that limits on rotation can be maintained
func update_rotation(_radian: float) -> void: pass

func _get_damage_dealer(starting_location : Vector2, _target : Object) -> DamageDealer:
	var damage_dealer : DamageDealer = get_damage_dealer_info().get_damage_dealer()
	if damage_dealer == null:
		push_warning("failed to load a damage_dealer")
	else:
		damage_dealer.setup_location(starting_location, _target.global_position)
		damage_dealer.set_global_rotation(starting_location.angle_to_point(_target.global_position))
		damage_dealer.set_damage(get_damage_amount())
		damage_dealer.set_collision_mask(_radar_sensor.get_collision_mask())
		damage_dealer.set_target_limit(get_damage_dealer_info().get_max_impact_count())
		damage_dealer.set_target(_target)
	return damage_dealer

func get_muzzle_locations(_target : Object = null) -> Array[Vector2]: 
	var _raw = global_position
	if _target is Node2D:
		return [_raw + _raw.direction_to(_target.global_position) * 16 ]
	return [_raw]
