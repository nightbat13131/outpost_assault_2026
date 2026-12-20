extends DamageDealer

@onready var lightning_visual: LightningVisual = $LightningVisual
const LIFE_LIMIT = 0.25

var _flicker_timer := LIFE_LIMIT * .25 : set = _set_flicker_timer

func _ready() -> void:
	super._ready()
	lightning_visual.set_global_target(_end_glob_location)
	if _target_object:
		_try_damage.call_deferred(_target_object)
	_lifespan = LIFE_LIMIT

func _process(_delta: float) -> void: 
	_flicker_timer -= (_delta * GameSpeed.get_delta_mod())

func _set_flicker_timer(value: float) -> void:
	if value <= 0.0:
		lightning_visual.recalculate()
		_flicker_timer = LIFE_LIMIT * .25
	else:
		_flicker_timer = value

func _move(_moded_delta: float) -> void: pass
