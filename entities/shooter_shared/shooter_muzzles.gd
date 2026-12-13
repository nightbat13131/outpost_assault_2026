class_name ShooterMuzzles extends Node
## get children is better than remembering positions because rotation moves the global positions
## Assumes that all children are muzzle locations

enum MuzzleOrder {SINGLE = 0, ALTERNATING = 1, ALL = 3, RANDOM = 4}

var current_index := 0: 
	set(value):
		current_index = value % get_child_count()

func get_muzzle_locations(order: MuzzleOrder = MuzzleOrder.SINGLE) -> Array[Vector2]:
	match order:
		MuzzleOrder.ALTERNATING:
			return _get_muzzle_location_series()
		MuzzleOrder.ALL:
			return _get_all_muzzle_locations()
		MuzzleOrder.RANDOM:
			return _get_muzzle_location_random()
		_:
			return _get_muzzle_location()

func _get_muzzle_location(index := 0) -> Array[Vector2]:
	return [get_child(index).get_global_position()]

func _get_all_muzzle_locations() -> Array[Vector2]:
	var out : Array[Vector2]
	for each in get_children():
		out.append(each.get_global_position())
	return out

func _get_muzzle_location_series() -> Array[Vector2]:
	var out : Array[Vector2]
	out = _get_muzzle_location(current_index)
	current_index += 1
	return out

## If multiple muzzles, refuses to return the same spot twice in a row.
func _get_muzzle_location_random() -> Array[Vector2]:
	var out : Array[Vector2]
	var children = get_children()
	if children.size() == 1:
		return _get_muzzle_location(0)
	else:
		var index := randi_range(0, children.size()-1)
		while index == current_index:
			index = randi_range(0, children.size()-1)
		out = _get_muzzle_location(index)
		current_index = index
	return out
