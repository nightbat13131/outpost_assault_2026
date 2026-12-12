class_name Save_Manager extends Node
## Autoload

const FILE_PATH_SETTINGS = &"user://settings_0.json"
const FILE_PATH_PROGRESS = &"user//progress_0.dat"

var _current_save_progress : SaveSlotProgress = null
var _current_save_settings : SaveSlotSettings = null

func _ready() -> void:
	_load_settings() 
	_load_progress()

func _load_progress() -> void: 
	_current_save_progress = SaveSlotProgress.new()
	if FileAccess.file_exists(FILE_PATH_PROGRESS):
		var file = FileAccess.open(FILE_PATH_PROGRESS, FileAccess.READ)
		_current_save_progress.load_from_string(file.get_as_text())
		_current_save_progress.request_save.connect(save_progress)
		file.close()

func _load_settings() -> void:
	_current_save_settings = SaveSlotSettings.new()
	if FileAccess.file_exists(FILE_PATH_SETTINGS):
		var file = FileAccess.open(FILE_PATH_SETTINGS, FileAccess.READ)
		_current_save_settings.load_from_string(file.get_as_text())
		_current_save_settings.changed.connect(save_settings)
		file.close()

func is_settings_ready() -> bool: return _current_save_settings != null

func is_progress_ready() -> bool: return _current_save_progress != null

func get_save_slot_settings() -> SaveSlotSettings: return _current_save_settings

func get_save_slot_progress() -> SaveSlotProgress:
	if _current_save_progress == null:
		_current_save_progress = SaveSlotProgress.new()
	return _current_save_progress

func save_settings() -> void:
	var file = FileAccess.open(FILE_PATH_SETTINGS, FileAccess.WRITE)
	file.store_string(get_save_slot_settings().to_save_string())
	file.close()

func save_progress() -> void:
	var file = FileAccess.open(FILE_PATH_PROGRESS, FileAccess.WRITE)
	file.store_string(get_save_slot_progress().to_save_string())
	file.close()
