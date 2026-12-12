@abstract
class_name Foundation extends Node2D

signal selected(node: Foundation)

enum FoundationType {NA = 0, OG = 1 , RADIO = 2}

#const SCENE_PATH = "uid://crf0po16hl0dv"
#const SCENE_PATH_OG = "uid://cpfajst60unk2"
#const SCENE_PATH = "uid://bk5nrgy052rvw"

static var foundation_paths : Dictionary[FoundationType, String] = {
	FoundationType.NA : "uid://crf0po16hl0dv",
	FoundationType.OG : "uid://cpfajst60unk2", 
	FoundationType.RADIO : "uid://csps68oo083y1"
}
static var broken_foundation_paths : Dictionary[FoundationType, String] = {
	FoundationType.NA : "uid://bk5nrgy052rvw", # base
	FoundationType.OG : "uid://5ueo0g1876r7", 
	FoundationType.RADIO: "uid://cgphjywrltmjo"
}

@warning_ignore("unused_private_class_variable")
var _display_info: DisplayHelper : get = get_display_info
var _is_selected : bool

@onready var _select_button: Button_Trigger_UI = %Button

func _ready() -> void:
	_select_button.selected.connect(on_selected)
	_post_ready.call_deferred() 

@abstract func _post_ready() -> void

@abstract func get_display_info() -> DisplayHelper

func on_selected() -> void: _set_is_selected(true)

func _set_is_selected(is_selected: bool) -> void:
	_is_selected = is_selected
	if _is_selected:
		DisplaySelected.request_display(get_display_info())
		selected.emit(self)

func _on_selection_cancled() -> void: _set_is_selected(false)

func uses_facing_radian() -> bool: return false

static func get_packed_scene_path(foundation_type: FoundationType) -> String:
	var out : String = foundation_paths.get(foundation_type)
	if out:
		return out
	return foundation_paths.get(FoundationType.NA, "")
