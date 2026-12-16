@tool
class_name CameraBinder extends Node2D
## Screen shake https://kidscancode.org/godot_recipes/4.x/2d/screen_shake/index.html
const SCREEN_SHAKE_BASE = 32.0
const SCREEN_SHAKE_DURATION = .50


@onready var _fog_of_war : FogOfWar = %FogOfWar
@onready var blood_screen: GridContainer = %BloodScreen

@export var debug := true
@export var _free_roam := false
@export var testing_index := 0 : 
	set(value): 
		if bounds.is_empty():
			testing_index = value
			return
		testing_index = abs(value % bounds.size())
		#testing_index = value
		_refresh_preview()

@export var bounds : Array[CameraBounds] = []

@warning_ignore("unused_private_class_variable")
@export_tool_button("Refresh", "CanvasLayer") var _redraw_press = _refresh_preview

@export var camera : BoundCamera

var bound_index := 0
var _shake_remaining := 0.0: set = _set_shake_remaining
var _shake_shift : int = 0
@export var _noise : Noise

static var _instance : CameraBinder

func _init() -> void:
	_instance = self
	tree_exiting.connect(_on_exiting_tree)

func _on_exiting_tree() -> void:
	if _instance == self:
		_instance = null

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	testing_index = testing_index # prevent outout bounds
	_set_shake_remaining(0.0)
	if _free_roam:
		camera._debug_freeroam = true
	for each_bound in bounds:
		if !each_bound.changed.is_connected(queue_redraw):
			each_bound.changed.connect(queue_redraw)
	if debug:
		trigger_bound_index(testing_index)
	else: 
		trigger_bound_index(0)

func _draw() -> void:
	var index := 0
	for each_bound in bounds:
		each_bound.draw_bounds(self, Color.from_hsv(index/float(bounds.size()), 1, 1 ))
		index += 1

func _process(delta: float) -> void:
	if _shake_remaining > 0.0:
		if Settings.get_screen_shake_intensity() <= 0.0: ## camera shake turned off mid shake
			_set_shake_remaining(0.0)
		delta *= GameSpeed.get_delta_mod()
		_shake_remaining -= delta

func _refresh_preview() -> void:
	if debug and camera:
		bound_index = clamp(testing_index, 0, bounds.size())
		camera.set_bound(bounds[testing_index])
	queue_redraw()
	camera.queue_redraw()

func _get_configuration_warnings() -> PackedStringArray:
	var warnings:Array = [
		"Camera Bounds Empty"]
	if bounds.is_empty():
		return warnings
	return []

func trigger_bound_index(index: int) -> void:
	if index < 0:
		## -1 used to skip calling indexes
		return
	elif index >= bounds.size():
		push_error("CameraBinder.trigger_bound_index out of bound index called, ", index)
		return
	camera.set_bound(bounds[index])
	if _fog_of_war:
		_fog_of_war.apply_bounds(bounds[index])

## Tell the game camera to point at the same location as the UI camera
static func trigger_camera_sync() -> void:
	if has_instance():
		get_instance()._trigger_camera_sync()

func _trigger_camera_sync() -> void: camera.remote_move_to(DisplaySelected.get_ui_camera_pos())

static func camera_shake() -> void:
	print("Camera Shake ", Time.get_date_dict_from_system())
	if has_instance():
		get_instance()._start_camera_shake()
	else:
		#print("Camera Shake ", Time.get_date_dict_from_system())
		pass

func _start_camera_shake() -> void:
	var mod = Settings.get_screen_shake_intensity()
	if mod <= 0.0: ## screen shake is turned off
		_set_shake_remaining(0.0)
		return
	if _noise == null:
		_noise = FastNoiseLite.new()
	_set_shake_remaining(SCREEN_SHAKE_DURATION * mod)

func _set_shake_remaining(value: float) -> void:
	var mod = Settings.get_screen_shake_intensity()
	if mod <= 0.0:
		_shake_remaining = 0.0
		_shake_shift = 0
		_noise.seed = randi()
	else:
		_shake_remaining = value
		_shake_shift += 1
	var quadratic = func(x): return (-4 * x * x  ) + (4 * x)
	var intensity : float = quadratic.call(Utilities.try_divide( _shake_remaining , SCREEN_SHAKE_DURATION * mod, 0.0 ) )
	intensity *= intensity
	## I did not like the rotation. 
	# camera.set_rotation((_noise.get_noise_2d( _noise.seed * 100, _shake_shift ) + .5 ) * intensity * mod * .02)
	camera.set_offset(
		Vector2(
			_noise.get_noise_2d( _noise.seed * 2 * 100, _shake_shift ) +.5, 
			_noise.get_noise_2d( _noise.seed * 3 * 100, _shake_shift ) +.5
			) * SCREEN_SHAKE_BASE * intensity * mod
	)
	## TODO - make the blood screen a seperate setting
	if blood_screen:
		blood_screen.modulate.a = intensity

static func has_instance() -> bool: return _instance != null

static func get_instance() -> CameraBinder: return _instance
