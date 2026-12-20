@icon ("res://addons/at-icons/node/dialogue.svg")
class_name DialogGroup extends Resource

signal dialog_complete

@export var _dialogs: Array[DialogInfo]

var _index := 0

func force_complete() -> void:
	var thing : DialogInfo
	var limit := 100
	while limit > 0:
		limit -= 1
		thing = get_dialog_info()
		if thing:
			print(thing.get_dialog())
		else:
			return

func get_dialog_info() -> DialogInfo:
	if _index >= _dialogs.size():
		dialog_complete.emit()
		return null
	_index += 1
	return _dialogs[_index-1]

func refresh() -> void: _index = 0
