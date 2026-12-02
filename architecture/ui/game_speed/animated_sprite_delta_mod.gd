class_name AnimatedSprite2DModded extends AnimatedSprite2D

const ANIMATION_WALKING = "walk"
const ANIMATION_DIE = "die"
const ANIMATION_SHOOT = "shoot"
const ANIMATION_IDLE = "idle"

const ANIMATION_DEFAULT = "default"

func _ready() -> void:
	GameSpeed.subscribe_to_speed_changes.call_deferred(_on_speed_change)

func _on_speed_change(delta_mod : float) -> void: set_speed_scale(delta_mod)
