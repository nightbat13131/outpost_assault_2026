class_name GameSpeed extends Control
## x8 and x16 have turned out to be unstable when using nav mesh and nav tiles. problem is likely the "distance to destination" calculation.
### unit path finding seems to break down - the units get to the end of the navigation path without getting the next point to travel to, 
### changing the speed to a slower number gets them back into pathfinding

signal speed_change(delta_mod: float)

static var _instance : GameSpeed: get = get_instance
static var _speed_mod := 1.0
static var _pause_from_popup := false
static var _pause_in_game := false


var _1x_button : Button_GameSpeed

func _init() -> void:
	_instance = self
	tree_exited.connect(_on_tree_exited)

func _ready() -> void:
	for each_child in get_children():
		if each_child is Button_GameSpeed:
			each_child.speed_pressed.connect(_on_speed_requested)
			if each_child.multiplier == 1.0:
				_1x_button = each_child
	_force_to_one()

func _on_tree_exited() -> void:
	if _instance == self:
		_instance = null
		_speed_mod = 1.0

func _on_pause_pressed() -> void: _pause_in_game = !_pause_in_game

func _on_speed_requested(multi: float) -> void:
	if multi == 0.0:
		_on_pause_pressed()
	## Clicking an already active speed returns speet to 1.0
	elif _speed_mod == multi:
		if multi != 1.0:
			_force_to_one()
	else:
		_speed_mod = multi
	_signal_change()

func _force_to_one() -> void: 
	if _1x_button:
		_1x_button.remote_press()
		_signal_change()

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
		get_instance()._force_to_one()

static func subscribe_to_speed_changes(callable: Callable) -> void:
	if has_instance():
		var signal_ = get_instance().speed_change
		if !signal_.is_connected(callable):
			signal_.connect(callable)
