
class_name Submarine
extends CharacterBody3D

#-- Propulsion
@export_group("Propulsion")
@export var max_forward_speed : float = 12.0
@export var max_reverse_speed : float = 4.0
@export var acceleration      : float = 1.5
@export var deceleration      : float = 0.35
@export var lateral_drag      : float = 1.5

#-- Steering
@export_group("Steering")
@export var max_turn_speed    : float = 0.45
@export var turn_acceleration : float = 0.35
@export var turn_deceleration : float = 0.25
@export var minimum_steering  : float = 0.2

#-- Diving Planes
@export_group("Diving")
@export var max_pitch       : float = 30.0
@export var pitch_speed     : float = 0.35
@export var pitch_response  : float = 0.3
@export var pitch_stability : float = 0.08

#-- Ballast
@export_group("Ballast")
@export var ballast_rate         : float = 0.35
@export var ballast_acceleration : float = 1.5
@export var vertical_drag        : float = 0.3
@export var max_vertical_speed   : float = 4.0

#-- Internal
var throttle : float = 0.0
var rudder   : float = 0.0
var planes   : float = 0.0

#_-
var ballast        : float = 0.0
var turn_velocity  : float = 0.0
var pitch_velocity : float = 0.0


#--
func _physics_process(delta : float) -> void:
	_read_input()
	_update_ballast(delta)
	_apply_steering(delta)
	_apply_pitch(delta)
	_apply_propulsion(delta)
	_apply_vertical_movement(delta)
	
	#--
	var previous_velocity : Vector3 = velocity
	
	#--
	move_and_slide()
	
	for i : int in get_slide_collision_count():
		var collision    : KinematicCollision3D = get_slide_collision(i)
		var collider     : Object               = collision.get_collider()
		var normal       : Vector3              = collision.get_normal()
		var impact_speed : float                = maxf(0.0, -previous_velocity.dot(normal))
		
		#--
		if impact_speed > 0.2:
			print("Impact -> %s" %str(impact_speed))


#-- Input
func _read_input() -> void:
	throttle = Input.get_axis("Walk Backward", "Walk Forward")
	rudder   = Input.get_axis("Walk Right", "Walk Left")
	planes   = Input.get_axis("Crouch", "Jump")


#-- Ballast
func _update_ballast(delta : float) -> void:
	var input : float = Input.get_axis(
		"Ballast Drain",
		"Ballast Fill"
	)
	
	#--
	ballast = move_toward(
		ballast,
		input,
		ballast_rate * delta
	)


#-- Steering
func _apply_steering(delta : float) -> void:
	var horizontal_speed : float = Vector2(
		velocity.x,
		velocity.z
	).length()
	
	#--
	var speed_factor : float = clampf(
		horizontal_speed / max_forward_speed,
		0.0,
		1.0
	)

	#--
	speed_factor = maxf(speed_factor, minimum_steering)
	
	#--
	var target_turn : float = rudder * max_turn_speed * speed_factor
	var response : float = turn_acceleration
	
	#--
	if is_zero_approx(rudder):
		response = turn_deceleration
	
	#--
	turn_velocity = move_toward(
		turn_velocity,
		target_turn,
		response * delta
	)
	
	#--
	rotate_y(turn_velocity * delta)


#-- Pitch
func _apply_pitch(delta : float) -> void:
	var horizontal_speed : float = Vector2(
		velocity.x,
		velocity.z
	).length()
	
	#--
	var speed_factor : float = clampf(
		horizontal_speed / max_forward_speed,
		0.0,
		1.0
	)
	
	#--
	speed_factor = maxf(speed_factor, minimum_steering)
	var target_pitch : float = planes * pitch_speed * speed_factor

	#--
	pitch_velocity = move_toward(
		pitch_velocity,
		target_pitch,
		pitch_response * delta
	)

	#--
	rotate_object_local(Vector3.RIGHT, pitch_velocity * delta)
	
	#--
	if is_zero_approx(planes):
		rotation.x = move_toward(
			rotation.x,
			0.0,
			pitch_stability * delta
		)
	
	#--
	rotation.x = clampf(
		rotation.x,
		deg_to_rad(-max_pitch),
		deg_to_rad(max_pitch)
	)


#-- Propulsion
func _apply_propulsion(delta : float) -> void:
	var forward      : Vector3 = -global_basis.z
	var target_speed : float   = 0.0

	#--
	if throttle > 0.0:
		target_speed = throttle * max_forward_speed
	elif throttle < 0.0:
		target_speed = throttle * max_reverse_speed
	
	#--
	var forward_speed : float = velocity.dot(forward)
	var response : float = acceleration

	#--
	if is_zero_approx(throttle):
		response = deceleration

	#--
	forward_speed = move_toward(
		forward_speed,
		target_speed,
		response * delta
	)
	
	#--
	var lateral : Vector3 = velocity - forward * velocity.dot(forward)
	lateral = lateral.move_toward(
		Vector3.ZERO,
		lateral_drag * delta
	)

	#--
	velocity = forward * forward_speed + lateral


#-- Vertical Movement
func _apply_vertical_movement(delta : float) -> void:
	var ballast_accel : float = -ballast * ballast_acceleration
	
	#--
	velocity.y += ballast_accel * delta
	velocity.y = move_toward(
		velocity.y,
		0.0,
		vertical_drag * delta
	)

	#--
	velocity.y = clampf(
		velocity.y,
		-max_vertical_speed,
		max_vertical_speed
	)
