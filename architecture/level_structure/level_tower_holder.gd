@tool
class_name TowerHolder extends Node2D

static var _instance : TowerHolder

var _last_index := 0

## because non- tower stuff gets in here like damage dealers.
var tower_children : Array[Foundation]  = []

func _init() -> void:
	_instance = self
	tree_exiting.connect(_on_exiting_tree)
	child_entered_tree.connect(_on_child_entered_tree)

func _ready() -> void:
	if Engine.is_editor_hint():
		_align_children()

func _align_children() -> void:
	for each_child in get_children():
		if each_child is Node2D:
			each_child.position = each_child.position.snapped(Vector2(16,16))

func _on_exiting_tree() -> void: 
	if _instance == self:
		_instance = null

static func has_instance() -> bool: return _instance != null

static func get_instance() -> TowerHolder: return _instance

func _on_child_selected(node: Node) -> void:
	#prints(node, "selected", tower_children.find(node))
	_last_index = tower_children.find(node)

func _on_child_entered_tree(node: Node) -> void:
	if Engine.is_editor_hint():
		return
	if node is Foundation:
		node.selected.connect(_on_child_selected)
		tower_children.append(node)
		node.tree_exiting.connect(_on_tower_child_leaving.bind(node))

func _on_tower_child_leaving(node: Node2D) -> void:
	while tower_children.has(node):
		tower_children.erase(node)

func _request_select_child(direction: int) -> void:
	var child : Foundation
	var limit := 100
	while limit > 0:
		limit -= 1
		_last_index = (_last_index + direction) % tower_children.size()
		child = tower_children[_last_index]
		if FogOfWar.is_within_game_view(child.global_position):
			child.on_selected()
			return

static func request_select_child(direction: int) -> void:
	if has_instance():
		get_instance()._request_select_child(direction)

static func add_damage_dealer(dealer: DamageDealer) -> bool:
	if has_instance():
		get_instance().add_child(dealer)
		return true
	return false
