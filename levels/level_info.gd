@tool
@icon ("res://addons/at-icons/node2d/map.svg")
class_name LevelInfo extends Resource

enum SaveFile_LevelID  { ## changing these numbers may break save files
	NA = 0,
	OG_LEVEL1 = 10001,
	OG_LEVEL2 = 10002,
	OG_LEVEL3 = 10003,
	OG_LEVEL4 = 10004,
	OG_LEVEL5 = 10005,
}

@export var _level_name: String: get = get_level_name
@export var _level_uid: String : get = get_level_path
@export var _save_id : SaveFile_LevelID
@export var _starting_gold: float = 1000

@export_category("Towers")
@export var _allow_all_towers := false
@export var _availalbe_towers : Array[TowerInfo_reference.TowerType] = []
@export_category("Outpost")
@export var _allow_all_outpost_upgrades := false
@export var _availalbe_outpost_upgrades : Array[PlayerOutpostUpgrades.UpgradeTypes] = []

@export_category("Dialog")
@export var _dialog_groups: Array[DialogGroup]
@export var _victory_dialog: DialogGroup

func get_level_name() -> String:
	if _level_name:
		return _level_name
	return "Nameless Level"

func get_level_path() -> String: return _level_uid

func on_level_start() -> void: GoldManager.on_level_start(_starting_gold)

func get_dialog_group(index: int) -> DialogGroup:
	if index >= _dialog_groups.size():
		push_warning(self, "send_dialog_group index out of bounds. index: ", index, " size: ", _dialog_groups.size())
		return null
	return _dialog_groups[index]

func get_victory_dialog() -> DialogGroup: return _victory_dialog

func on_vitory() -> void:
	if _save_id == SaveFile_LevelID.NA:
		push_warning("SaveFile_LevelID not set for ", get_level_name(), " using UID ", get_level_path())
	else: 
		SaveManager.get_save_slot_progress().add_level_to_completed(_save_id)

func is_tower_available(tower: TowerInfo_reference.TowerType) -> bool: 
	if _allow_all_towers:
		return true
	return _availalbe_towers.has(tower)

func is_player_outpost_upgrade_available(upgrade: PlayerOutpostUpgrades.UpgradeTypes) -> bool: 
	if _allow_all_outpost_upgrades:
		return true
	return _availalbe_outpost_upgrades.has(upgrade)

func is_level_completed() -> bool: 
	var save : SaveSlotProgress = SaveManager.get_save_slot_progress()
	if save:
		return save.is_level_completed(_save_id)
	return false
