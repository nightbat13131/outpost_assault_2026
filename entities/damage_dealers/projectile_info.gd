@icon ("res://addons/at-icons/node/bullseye.svg")
class_name  DamageDealerInfo  extends DamageDealerInfo_Reference

@export var _damage_dealer_type := DamageDealerType.BULLET
@export var _speed : float = 500.0
@export var _damage := 3.0
@export var _projectile_spread_deg := 1.0
@export var _max_impact_count := 1

func get_damage_dealer() -> DamageDealer:
	var packed : PackedScene = load(get_damage_dealer_type_path(_damage_dealer_type))
	if packed:
		return packed.instantiate()
	return null

func get_speed() -> float: return _speed

func get_damage() -> float: return _damage

func get_projectile_spread_radian() -> float: return deg_to_rad( randf_range(0, _projectile_spread_deg ) * [1, -1].pick_random() )

func get_max_impact_count() -> int: return _max_impact_count
