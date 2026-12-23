@tool
class_name SpawnerBuilding extends SpawnPoint

signal died()

## When building is detroyed, this builds the rubble. Set the rubble type on this object.
@onready var _foundation_points: BrokenFoundationSpawner = %FoundationPoints
## The building that is the body of this spawner
@onready var _building: Building2D = %Building
## Gold Reward when building is destroyed.
@export var _kill_reward := 300.0
## Starting health for the Building
@export var _building_health := 100.0

func _ready() -> void:
	super._ready()
	_setup_building()

func _setup_targets() -> void:
	for each in get_children():
		if each is SpawnPoint:
			_targets.append(each)

func is_type_valid(spawn_type: EnemyUnitInfo.EnemySpawnTypes) -> bool:
	for each in _targets:
		if each is SpawnPoint:
			if each.is_type_valid(spawn_type):
				return true
	if super.is_type_valid(spawn_type):
		return true
	return false

func get_target_glob_location(spawn_type: EnemyUnitInfo.EnemySpawnTypes) -> Vector2:
	var out : Vector2 = global_position
	for each in _targets:
		if each is SpawnPoint:
			if each.is_type_valid(spawn_type):
				out = each.get_target_glob_location(spawn_type)
	return out

func _setup_building() -> void:
	if Engine.is_editor_hint():
		return
	_building.set_max_health(_building_health, true)
	if _building.has_signal("died"):
		_building.set_max_health(_building_health)
		_building.died.connect(_on_building_died)
	else:
		prints(self, "somehow doesn't find died signal on ", _building)
	_building.set_collision_layer_value(RadarSensor.CollisionLayer.COLLISION_ENEMY_BUILDING, true)

func _on_building_died() -> void:
	is_disabled = true
	died.emit()
	_foundation_points.activate(_building.get_display_info())
	GoldManager.earn_gold(_kill_reward, GoldManager.ProfitType.ENEMY_BUILDING_DESTROYED)

func _death_animation_complete() -> void:
	if Engine.is_editor_hint():
		return
	_foundation_points.activate(_building.get_display_info())
	queue_free()
