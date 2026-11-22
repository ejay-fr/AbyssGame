extends Camera3D

@export var target : Node3D

#--
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event : InputEvent) -> void:
	if event is InputEventMouseMotion:
		var motion : Vector2 = -event.relative * 0.001

		rotation.y += motion.x
		rotation.x = clamp(
			rotation.x + motion.y,
			deg_to_rad(-89),
			deg_to_rad(89)
		)

#--
func _physics_process(delta : float) -> void:
	global_position = global_position.lerp(
		target.global_position,
		clampf(12.0 * delta, 0.0, 1.0)
	)
