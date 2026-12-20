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
