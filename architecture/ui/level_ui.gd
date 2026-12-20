class_name GameLevelUI extends CanvasLayer

static var _instance : GameLevelUI : get = get_instance
@onready var level_viewport: LevelViewport = %LevelViewport
@onready var full_screen: HBoxContainer = %FullScreen
@onready var level_controls: VBoxContainer = %LevelControls

@export var is_left = true

func _init() -> void:
	_instance = self
	tree_exiting.connect(_on_exiting_tree)

func _ready() -> void:
	#deactivate()
	if is_left:
		full_screen.move_child(level_controls, 0)
	else: 
		full_screen.move_child(level_controls, -1)

func _on_exiting_tree() -> void: 
	if _instance == self:
		_instance = null

func activate() -> void:
	set_physics_process(true)
	show()

func _deactivate() -> void:
	hide()
	set_physics_process(false)

func _show_level(level: PackedScene) -> void:
	activate()
	level_viewport.add_level(level.instantiate())

static func has_instance() -> bool: return _instance != null

static func get_instance() -> GameLevelUI: return _instance

static func show_level(level: PackedScene) -> void:
	if level == null:
		push_error("GameLevelUI.show_level called with a null level")
	else: 
		if has_instance():
			get_instance()._show_level(level)

static func request_deactivate() -> void:
	Level.request_close()
	if has_instance():
		get_instance()._deactivate()

static func request_subviewport() -> SubViewport: 
	if has_instance():
		return get_instance().level_viewport
	return null
