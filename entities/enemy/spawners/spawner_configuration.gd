@icon ("res://addons/at-icons/node3d/flock.svg")
class_name SpawnerConfig extends Resource

@export_group("Wave")
## Which level waves to participate in. No entries means every wave. 
@export var _waves : Array[int]
## Used to stager when spawners start within the same wave
@export var _inital_delay : float = 0.05
## Hard enemy limit - if would go over this limit, spawning is skipped. Espeically 
## important for infinit spaws to prevent freezing or preserve rarity of certain spawns.
@export_range(1,100,1) var _hard_spawn_cap := 100


@export var spawn_types : Dictionary[EnemyUnitInfo.EnemyTypes, int] = {}

@export_group("Cluster")
## Seconds between Clusters. Once the last mob in a pulse spanwns, how long untill the next cluster starts?
@export_range(0.5, 5.0, .5) var _cluster_gap := 2.0
## How many pulse are going to spawn for this wave. -1 is infinite. 
@export_range(-1, 100, 1) var _cluster_per_wave: int = 10

## How many units spawn in each cluster
@export_range(1,100, 1) var _cluster_units: int = 1
## Seconds between spawning units within the cluster. Only relevant when _cluster_units > 1
@export_range(0.1, 10.0, .01) var _spawn_wait := 1.5
@export_group("")
@warning_ignore("unused_private_class_variable")
@export var _notes : String

var _unit_picker : WeightedPicker

func is_wave_match(wave_id : int) -> bool:
	if _unit_picker == null:
		_unit_picker = WeightedPicker.new(spawn_types)
	if _waves.is_empty():
		return true
	return _waves.has(wave_id)

## How many seconds after wave starts to do first spawn of first cluster
func get_init_timer() -> float: return _inital_delay

## How many seconds after the last spawn of a cluster to do the firs spawn of the next cluster
func get_cluster_between_time() -> float: return _cluster_gap

## How many seconds between units within same cluster.
func get_spawn_wait_time() -> float: return _spawn_wait

## Enemy type to be spawned based on weights
func get_enemy_type() -> EnemyUnitInfo.EnemyTypes:
	if _unit_picker == null:
		_unit_picker = WeightedPicker.new(spawn_types)
	return _unit_picker.pick_one()

## How many units spawn total in wave
func get_wave_spawn_limit() -> float : 
	if _has_infinate_clusters():
		return INF
	return _cluster_units * _cluster_per_wave

## How many units spawn in each cluster
func get_cluster_spawn_limit() -> int : return _cluster_units

func _has_infinate_clusters() -> bool: return _cluster_per_wave < 0

func get_hard_spawn_cap() -> int: return _hard_spawn_cap

class WeightedPicker:
	var _total: float = 0
	var _choices: Dictionary[EnemyUnitInfo.EnemyTypes, int]
	
	func _init(dict : Dictionary[EnemyUnitInfo.EnemyTypes, int]) -> void: 
		populate_choices(dict)
	
	func pick_one() -> EnemyUnitInfo.EnemyTypes:
		if _choices.is_empty():
			push_warning(self, "Has 0 Enemy types set")
			return EnemyUnitInfo.EnemyTypes.DEBUG_WALKER
		if _choices.size() == 1:
			return _choices.keys()[0]
		var roll : float = randf_range(0, _total)
		var current_weight : float = 0
		for key in _choices.keys():
			current_weight = _choices[key]
			if roll <= current_weight:
				return key
			roll -= current_weight
		return EnemyUnitInfo.EnemyTypes.DEBUG_WALKER

	## clearing out any 0 entries 
	func populate_choices(dict : Dictionary[EnemyUnitInfo.EnemyTypes, int]) -> void: 
		var weight: int
		if _total != 0:
			push_warning("_total didn't start at 0") # because I removed _total = 0.0 and want to make sure i don't need it
		for key in dict.keys().duplicate():
			weight = dict[key]
			if weight > 0:
				_choices[key] = weight
				_total += weight
