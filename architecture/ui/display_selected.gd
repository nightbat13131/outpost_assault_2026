class_name DisplaySelected  extends Control

static var _instance: DisplaySelected
static var _null_information : DisplayHelper

var _information : DisplayHelper
@onready var display_name: Label = %DisplayName
@onready var display_health: HealthUI = %Display_Health
@onready var clip_reload_ui: ClipReloadUI = %ClipReloadUI
@onready var display_selected_viewport: DisplaySelected_SubViewport = %DisplaySelectedViewport
@onready var purchase_interface: PurchaseInterface = %PurchaseInterface
@onready var tower_interface: DisplayTowerInterface = %TowerInterface
@onready var display_nothing_button: Button = %DisplayNothing_Button
@onready var radar_radian_control: RadarRadianControler = %RadarRadianControl

func _init() -> void:
	_instance = self
	if _null_information == null:
		_null_information = DisplayHelper.new(null, null, null, null)

func _ready() -> void:
	
	_apply_information(null)

static func has_instance() -> bool: return _instance != null

static func get_instance() -> DisplaySelected: return _instance

static func request_display(info: DisplayHelper) -> bool:
	if has_instance():
		get_instance()._apply_information(info)
		return true
	return false

static func replace_information(old_info: DisplayHelper, new_info: DisplayHelper) -> bool:
	if old_info == new_info: 
		return false
	if has_instance():
		return get_instance()._replace_information(old_info, new_info)
	return false

static func cancle_display(info: DisplayHelper) -> void:
	if has_instance():
		get_instance()._cancel_information(info)

func _apply_information(info: DisplayHelper) -> void:
	if info == null: 
		# allows correctly processing when nothing is selected. 
		# leave _null_information protection at this layer incase internal null
		# like _replace_information can send. 
		info = _null_information
		display_nothing_button.hide()
		PurchaseInterface.disable()
	else:
		display_nothing_button.show()
	if !_information == info: 
		if _information:
			_information.selection_ended.call_deferred()
		# block repeat calls to some values
		_information = info
		 #_aim_camera()
		
		display_name.set_text(_information.get_display_name())
	# allow repeat calls / allow refresh
	display_selected_viewport.set_camera_focus(_information) # _information.get_camera_position2d())
	radar_radian_control.apply_information(_information)
	display_health.set_health_info(_information.get_health_info())
	purchase_interface.apply_purchase_manager(_information.get_purchaser(0), 0)
	purchase_interface.apply_purchase_manager(_information.get_purchaser(1), 1)
	tower_interface.set_manager(_information.get_tower_context_manager())
	clip_reload_ui.set_reload_info(_information.get_reload_info())


## Re-apply the information if the requesting info is the same object as current info
## Curreonly only allows health UI changes are called 
static func request_refresh(info: DisplayHelper) -> void:
	if has_instance():
		get_instance()._refresh_information(info)

## Apply the new information IF the old information matches the current display
## usecase example: broken foundation upgraded to tower. 
func _replace_information(old_info: DisplayHelper, new_info: DisplayHelper) -> bool:
	if old_info == _information:
		_apply_information(new_info)
		return true
	return false

## If the sent information is what's being displayed, remove it.
func _cancel_information(info: DisplayHelper) -> void:
	if info != _information: # no action needed
		return
	_apply_information(_null_information)

## If the sent information is the the same as what's being displayed, 
## reapply the display. 
func _refresh_information(info: DisplayHelper) -> void:
	if info != _information: # no action needed
		return
	_apply_information(info)

static func get_ui_camera_pos() -> Vector2:
	if has_instance():
		return get_instance().display_selected_viewport.get_camera_pos()
	return Vector2.ZERO
