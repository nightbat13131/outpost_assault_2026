class_name Shooter_Lightning extends Shooter
## may rotate for cosmetics, but should not rotate for shooting

var __draw_target : Vector2

func turn_towards(_delta_moded: float, _target_global_pos: Vector2) -> void: pass

func turn_towards_default(_delta_moded: float) -> void: pass

func _is_aim_colliding() -> bool: return true

## use as a "set_rotation" so that limits on rotation can be maintained
func update_rotation(_radian: float) -> void: pass

func _shoot(_target : Node2D = null) -> void:
	if _projectile_info == null:
		push_error("no projectile information to shoot with")
		return
	__draw_target = _target.global_position
	queue_redraw()
	var projectile : Projectile # = _projectile.instantiate()
	var shot_count := 0
	var radian = global_position.angle_to_point(_target.global_position)
	print(radian)
	for each_position in get_muzzle_locations():
		projectile = get_projectile_info().get_projectile()
		projectile.setup(
			each_position, 
			#global_rotation + get_projectile_spread_radian(), 
			radian, 
			get_projectile_speed(), 
			get_projectile_damage(),
			get_projectile_range(),
			_radar_sensor.get_collision_mask(),
			null)
		if TowerHolder.get_instance():
			TowerHolder.get_instance().add_child(projectile)
			shot_count += 1
		else:
			push_warning("no home for projetile to get added to")
	get_reload_info().shots_fired(shot_count)

func _draw() -> void:
	draw_line(
		Vector2.ZERO, to_local(__draw_target), Color.BLACK, 5 
	)
