class_name ButtonGroup_Speed extends ButtonGroup

func get_speed_buttons() -> Array[Button_GameSpeed]:
	var out : Array[Button_GameSpeed] = []
	for each in get_buttons():
		if each is Button_GameSpeed:
			out.append(each)
	return out

func remote_press_by_mult(mult: float)-> void: 
	for each in get_speed_buttons():
		if each.multiplier == mult:
			each.remote_press()
			return 

func none_pressed() -> bool: return get_pressed_button() == null

## -1 for no buttons are pressed
func get_pressed_mult() -> float:
	var a = get_pressed_button()
	if a:
		if a is Button_GameSpeed:
			return a.multiplier
	return -1
