@tool
class_name Spawner extends Node2D

## This Spawner is participating in the wave.
signal spawner_started(spawner: Spawner)
## This Spawner is done participating in the wave.
signal spawner_stopped(spawner: Spawner)

signal enemy_spawned(unit: EnemyUnit)

var spawn_points : Array[SpawnPoint] = []
#var tilemap_directions : TileMapLayer_Directions

@export var _spawn_configuration : SpawnerConfig 
@export var _spawn_building : Building2D

#region GettingRetired

@export_category("Wave")
## Which level waves to participate in. No entries means every wave. 
@export var _waves : Array[int]
## Used to stager when spawners start within the same wave
@export var _inital_delay : float = 0.05
## Seconds between Pulses
@export_range(0.5, 5.0, .5) var _pulse_gap := 2.0
## How many pulse are going to spawn for this wave. -1 is infinite. 
@export_range(-1, 100, 1) var _pulse_per_wave: int = 10

## Hard enemy limit - if would go over this limit, spawning is skipped. Espeically 
## important for infinit spaws to prevent freezing. Also used to preserve rarity of certain spawns.
@export_range(1,100,1) var _hard_spawn_cap := 100

## Seconds between spawning units within the pulse
@export_range(0.1, 10.0, .01) var _spawn_speed := 1.5
## How many units spawn in each pulse
@export_range(1,100, 1) var _pulse_unit_volume: int = 1

@export var spawn_types : Dictionary[EnemyUnitInfo.EnemyTypes, int] = {}

#endregion

## Gradually increase the speed at which clusters trigger
var _cluster_trigger_mod := 1.0 :
	set(value):
		_cluster_trigger_mod = clampf(value, 0.1, 1.0)

## Use with _enemies_per_pulse
var _enemy_spawned_count := 0 
## Use with _hard_spawn_cap to limit spawns
var _active_enemy_count:= 0

## Parent node for spawned units get added to as children.
var _unit_container: Node2D: set = set_unit_container, get = get_unit_container

## Used to indicate the Spawn Point is destroyed
var _is_disabled := false 

@onready var _timer := TimerModded.new(_inital_delay)

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	add_child(_timer) ## needs to be a node in tree to get process called on it
	_timer.timeout.connect(_on_timer_timeout)
	_populate_spawn_points()

func _draw() -> void:
	if !Engine.is_editor_hint():
		return
	for each in spawn_points:
		draw_line(
			Vector2.ZERO, to_local(each.global_position), Color.AQUA, 5.0
		)

func _populate_spawn_points() -> void: ## TODO: update after rebuilding Building logic
	for each_child in get_children():
		if each_child is SpawnPoint:
			if !each_child.is_disabled:
				if !spawn_points.has(each_child):
					spawn_points.append(each_child)
	while spawn_points.has(null): # because this problem has come up
		spawn_points.erase(null)
	queue_redraw()

func set_unit_container(node: Node2D) -> void: _unit_container = node

func get_unit_container() -> Node2D:
	if _unit_container: 
		return _unit_container
	return self

func _get_spawn_configuration() -> SpawnerConfig:
	if _spawn_configuration == null:
		_spawn_configuration = SpawnerConfig.new()
	return _spawn_configuration

func start_wave(wave_number: int) -> void:
	if _is_disabled: ## TODO: related to building logic 
		return
	if _get_spawn_configuration().is_wave_match(wave_number): 
		_enemy_spawned_count = 0
		_cluster_trigger_mod = 1.0
		spawner_started.emit(self)
		_update_timer() 

func _get_spawn_count_wave() -> int: return _enemy_spawned_count

func _get_wave_spawn_limit() -> float : return _get_spawn_configuration().get_cluster_spawn_limit()

func _on_timer_timeout() -> void:
	if _is_disabled:
		return
	_spawn_new_enemy(_pick_enemy())

func _update_timer() -> void:
	## all enemy have spawned for wave
	if _enemy_spawned_count >= _get_spawn_configuration().get_wave_spawn_limit():
		_end_wave()
		return
	## Wave just started
	if _enemy_spawned_count == 0:
		_timer.set_wait_time(_get_spawn_configuration().get_init_timer())
	## Last spawn filled the cluster
	elif _enemy_spawned_count % _get_spawn_configuration().get_cluster_spawn_limit() == 0:
		_timer.set_wait_time(_get_spawn_configuration().get_cluster_between_time() * _cluster_trigger_mod)
		_cluster_trigger_mod *= .97
	else:
		_timer.set_wait_time(_get_spawn_configuration().get_spawn_wait_time())
	_timer.start()

func _spawn_new_enemy(enemy_type: EnemyUnitInfo.EnemyTypes) -> void:
	# skip this spawn
	if _active_enemy_count >= _get_spawn_configuration().get_hard_spawn_cap():
		_timer.set_wait_time(_get_spawn_configuration().get_spawn_wait_time())
		_timer.start()
		return
	var next_enemy_path: = EnemyUnitInfo.get_enemy_scene_path(enemy_type)
	if !next_enemy_path:
		push_error("Failed to get enemy scene path", enemy_type)
		return
	var next_enemy_packed_scene: PackedScene = load(next_enemy_path)
	var next_enemy_instance: EnemyUnit = next_enemy_packed_scene.instantiate()
	next_enemy_instance.set_position( _get_spawn_glob_location( next_enemy_instance.get_spawn_type()) ) 
	get_unit_container().add_child(next_enemy_instance)
	next_enemy_instance.died.connect(_on_unit_death)
	_active_enemy_count += 1
	_enemy_spawned_count += 1
	enemy_spawned.emit(next_enemy_instance)
	_update_timer()

func _get_spawn_glob_location(enemy_type: EnemyUnitInfo.EnemySpawnTypes) -> Vector2:
	if spawn_points.is_empty():
		#push_warning(self, " has no spanw_points")
		return global_position
	spawn_points.shuffle() 
	for each_point in spawn_points:
		if each_point:
			if each_point.is_type_valid(enemy_type):
				return each_point.get_target_glob_location()
	push_warning(self, " no spawn point match with enemey type: ", enemy_type)
	return spawn_points[0].get_target_glob_location()

func _pick_enemy() -> EnemyUnitInfo.EnemyTypes: return _get_spawn_configuration().get_enemy_type()

func _end_wave() -> void: spawner_stopped.emit(self)

func _on_unit_death(_unit) -> void: _active_enemy_count -= 1
