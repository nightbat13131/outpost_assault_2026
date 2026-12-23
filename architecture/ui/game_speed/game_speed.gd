class_name GameSpeed extends Control
## x8 and x16 have turned out to be unstable when using nav mesh and nav tiles. problem is likely the "distance to destination" calculation.
### unit path finding seems to break down - the units get to the end of the navigation path without getting the next point to travel to, 
### changing the speed to a slower number gets them back into pathfinding

signal speed_change(delta_mod: float)

static var _instance : GameSpeed: get = get_instance
static var _speed_mod := 1.0
static var _pause_from_popup := false
static var _pause_in_game := false

@export var _button_group : ButtonGroup_Speed = null

func _init() -> void:
	_instance = self
	tree_exited.connect(_on_tree_exited)

func _ready() -> void:
	for each_button in _get_buttons():
		each_button.speed_toogle.connect(_on_button_change)
	_remote_press_by_multi(1.0)

func _on_tree_exited() -> void:
	if _instance == self:
		_instance = null
		_speed_mod = 1.0

func _get_buttons() -> Array[Button_GameSpeed]: 
	if _button_group:
		return _button_group.get_speed_buttons()
	return []

func _on_button_change(multiplier: float, toggled_on: bool) -> void:
	if toggled_on: 
		if multiplier == 0.0:
			_pause_in_game = true
		else: 
			_pause_in_game = false
			_speed_mod = multiplier
	else:
		if _button_group.none_pressed(): 
			if multiplier == 0.0:
				_pause_in_game = false
				_remote_press_by_multi(_speed_mod)
			else: 
				_remote_press_by_multi(1.0)
	_signal_change() 

func _remote_press_by_multi(multi: float) -> void:
	if _button_group:
		_button_group.remote_press_by_mult(multi)

func _signal_change() -> void: speed_change.emit(GameSpeed.get_delta_mod())

static func get_delta_mod() -> float: 
	if _pause_from_popup or _pause_in_game:
		return 0.0
	return _speed_mod

static func has_instance() -> bool: return _instance != null

static func get_instance() -> GameSpeed: return _instance

static func request_pause_from_popup(is_paused: bool) -> void: 
	_pause_from_popup = is_paused
	if has_instance():
		get_instance()._signal_change()

static func on_level_start() -> void:
	_pause_in_game = false
	if has_instance():
		get_instance()._remote_press_by_multi(1.0)

static func subscribe_to_speed_changes(callable: Callable) -> void:
	if has_instance():
		var signal_ = get_instance().speed_change
		if !signal_.is_connected(callable):
			signal_.connect(callable)
