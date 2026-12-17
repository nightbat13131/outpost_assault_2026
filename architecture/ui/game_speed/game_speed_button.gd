@tool
class_name Button_GameSpeed extends ButtonEnhanced

signal speed_toogle(multiplier: float, toggled_on: bool)

signal speed_pressed(multiplier: float)
signal toggle_pause(do_pause: bool)

@export var multiplier : float 

func _ready() -> void:
	super._ready()
	#if multiplier == 0.0:
	toggled.connect(_on_toggle)
	_update_button_text()

func _update_button_text() -> void:
	var text_ = ""
	if multiplier >= 1.0:
		text_ = str(int(multiplier)) + "x"
	elif multiplier > 0.0:
		text_ = "%.2f"%[multiplier]
	else: 
		if button_pressed:
			text_ = "|>"
		else:
			text_= "||"
	set_text(text_)

func _on_toggle(toggled_on: bool) -> void:
	toggle_pause.emit.call_deferred(toggled_on)
	speed_toogle.emit(multiplier, toggled_on)
	_update_button_text()

func _on_pressed() -> void:
	if multiplier > 0.0:
		speed_pressed.emit(multiplier)

func remote_press() -> void:
	if !button_pressed:
		set_pressed(true)
		pressed.emit()
