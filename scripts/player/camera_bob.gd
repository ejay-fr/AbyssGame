class_name CameraBob
extends Node3D

#--
@export var player : Player

#--
@export_category("Configuration")
@export var bob_frequency : float = 10.0
@export var bob_amplitude : float = 0.08
@export var bob_smoothing : float = 12.0

#--
var enabled : bool = true

#--
var origin_pos : Vector3
var target_pos : Vector3
var bob_time   : float = 0.0

#--
func _ready() -> void:
	origin_pos = position

func _process(delta : float) -> void:
	var horizontal_velocity : Vector3 = player.get_horizontal_velocity()
	var velocity : float = horizontal_velocity.length()
	var intensity : float = clampf(
		velocity / player.walk_speed,
		0.0,
		1.0
	)

	#--
	if enabled and player.is_on_floor() and intensity > 0.01:
		bob_time += delta * bob_frequency * intensity

		#--
		var bobble_x : float = cos(bob_time) * bob_amplitude
		var bobble_y : float = abs(sin(bob_time)) * bob_amplitude

		#--
		target_pos = origin_pos + Vector3(
			bobble_x,
			bobble_y,
			0.0
		) * intensity
	else:
		target_pos = origin_pos
	
	#--
	position = position.lerp(
		target_pos,
		1.0 - exp(-bob_smoothing * delta)
	)
