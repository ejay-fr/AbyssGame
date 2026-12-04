
class_name SwimmingController
extends Node

#-- Signals
signal entered(speed : float)
signal exited
signal camera_submerged
signal camera_surfaced

#-- References
@onready var water_loop : AudioStreamPlayer = $under_water_loop
@onready var splash_bank : SoundBank = $splash_bank
@onready var no_gear_effect : ColorRect = $underwater_effect/no_gear
@onready var player : Player = get_parent()

#-- Swimming
@export_category("Swimming")
@export var swim_speed : float = 2.5
@export var swim_acceleration : float = 4.0
@export var vertical_swim_speed : float = 3.0
@export var max_sink_speed : float = 2.0

#-- Surface
@export_category("Surface")
@export var surface_resistance : float = 6.0
@export var surface_slowdown_depth : float = 1.0
@export var surface_exit_height : float = 0.25

#-- Buoyancy
@export_category("Buoyancy")
@export var sink_acceleration : float = 1.5
@export var surface_offset : float = 0.4
@export var enter_depth : float = 0.8

#-- Entry
@export_category("Water Entry")
@export var entry_duration : float = 0.4
@export var entry_damping : float = 12.0

#-- Penalty
@export_category("Penalty")
@export var penalize : bool = false
@export var penalty_speed_multiplier : float = 0.5
@export var penalty_sink_multiplier : float = 1.5

#-- Private Variables
var is_swimming : bool = false
var is_camera_submerged : bool = false
var ocean : Ocean
var entry_timer : float = 0.0


#-- Public Methods
func update_swimming(delta : float) -> bool:
	update_camera_submersion()

	if ocean == null:
		if is_swimming:
			is_swimming = false
			entry_timer = 0.0
			water_loop.playing = false
			exited.emit()

		return false

	var water_height : float = ocean.get_wave_height(player.global_position)
	var depth : float = water_height - player.global_position.y

	if not is_swimming:
		if depth > enter_depth:
			is_swimming = true
			entry_timer = entry_duration

			var entry_speed : float = maxf(-player.velocity.y, 0.0)

			splash_bank.play_random()
			water_loop.playing = true
			entered.emit(entry_speed)
	else:
		if depth <= -surface_exit_height:
			is_swimming = false
			entry_timer = 0.0
			water_loop.playing = false
			exited.emit()

	if not is_swimming:
		return false

	var speed_multiplier : float = 1.0
	var sink_multiplier : float = 1.0

	if penalize:
		speed_multiplier = penalty_speed_multiplier
		sink_multiplier = penalty_sink_multiplier

	var input_dir : Vector2 = player.input_direction
	var direction : Vector3 = (
		player.global_transform.basis *
		Vector3(input_dir.x, 0.0, input_dir.y)
	).normalized()

	var target_speed : float = swim_speed * speed_multiplier

	player.velocity.x = move_toward(
		player.velocity.x,
		direction.x * target_speed,
		swim_acceleration * delta
	)

	player.velocity.z = move_toward(
		player.velocity.z,
		direction.z * target_speed,
		swim_acceleration * delta
	)

	var vertical_input : float = Input.get_axis(
		"Crouch",
		"Jump"
	)

	var target_vertical_speed : float = -max_sink_speed * sink_multiplier
	var vertical_acceleration : float = sink_acceleration * sink_multiplier

	if vertical_input > 0.0:
		target_vertical_speed = vertical_swim_speed * speed_multiplier
		vertical_acceleration = swim_acceleration
	elif vertical_input < 0.0:
		target_vertical_speed = -max_sink_speed * 1.75 * sink_multiplier
		vertical_acceleration = swim_acceleration

	player.velocity.y = move_toward(
		player.velocity.y,
		target_vertical_speed,
		vertical_acceleration * delta
	)

	if entry_timer > 0.0:
		var entry_weight : float = clampf(
			entry_timer / maxf(entry_duration, 0.001),
			0.0,
			1.0
		)

		var damping : float = entry_damping * entry_weight

		if player.velocity.y < target_vertical_speed:
			player.velocity.y = move_toward(
				player.velocity.y,
				target_vertical_speed,
				damping * delta
			)

		entry_timer = maxf(entry_timer - delta, 0.0)

	var surface_height : float = water_height - surface_offset
	var distance_to_surface : float = surface_height - player.global_position.y

	if player.velocity.y > 0.0:
		var resistance : float = 1.0 - smoothstep(
			0.0,
			surface_slowdown_depth,
			distance_to_surface
		)

		player.velocity.y = move_toward(
			player.velocity.y,
			0.0,
			surface_resistance * resistance * delta
		)

	return true


func update_camera_submersion() -> void:
	var submerged : bool = false

	if ocean != null:
		var camera_position : Vector3 = player.head.global_position
		var water_height : float = ocean.get_wave_height(camera_position)
		var camera_depth : float = water_height - camera_position.y

		if is_camera_submerged:
			submerged = camera_depth > -surface_exit_height
		else:
			submerged = camera_depth > 0.0

	if submerged == is_camera_submerged:
		return

	is_camera_submerged = submerged

	if is_camera_submerged:
		camera_submerged.emit()
	else:
		camera_surfaced.emit()
