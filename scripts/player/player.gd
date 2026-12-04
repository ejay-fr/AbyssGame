
class_name Player
extends CharacterBody3D

#-- References
@onready var swimming_controller : SwimmingController = $swimming_controller
@onready var head : PlayerLook = $head

#-- Movement
var walk_speed : float = 3.25
var sprint_speed : float = 5.5
var crouch_speed : float = 0.5
var jump_power : float = 3.5
var gravity : float = 15.0

#-- Acceleration
var ground_acceleration : float = 11.0
var air_acceleration : float = 1.8

#--
var move_speed : float = walk_speed
var acceleration : float = ground_acceleration
var movement_disabled : bool = false
var input_direction : Vector2

#-- References
var game_world : GameWorld
var current_boat : Boat
var last_boat_transform : Transform3D

#-- States
var states : Dictionary[String, bool] = {
	"sprinting" : false,
	"crouching" : false,
	"climbing" : false,
}


#-- Physics
func _physics_process(delta : float) -> void:
	if states.climbing:
		_apply_ladder()
		return
	
	#--
	follow_boat()
	
	#--
	if movement_disabled:
		return
	
	input_direction = Input.get_vector(
		"Walk Left",
		"Walk Right",
		"Walk Forward",
		"Walk Backward"
	)
	
	#--
	if swimming_controller.update_swimming(delta):
		move_and_slide()
		return
	
	#-- Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	#-- Jump
	if not movement_disabled and Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = jump_power

	#-- Acceleration
	acceleration = ground_acceleration if is_on_floor() else air_acceleration

	var direction : Vector3 = (
		transform.basis * Vector3(input_direction.x, 0.0, input_direction.y)
	).normalized()

	#-- Movement
	if not movement_disabled and direction != Vector3.ZERO:
		velocity.x = lerpf(
			velocity.x,
			direction.x * move_speed,
			acceleration * delta
		)

		velocity.z = lerpf(
			velocity.z,
			direction.z * move_speed,
			acceleration * delta
		)
	else:
		velocity.x = lerpf(velocity.x, 0.0, acceleration * delta)
		velocity.z = lerpf(velocity.z, 0.0, acceleration * delta)

	#-- Move and detect boat
	if not movement_disabled:
		move_and_slide()
		update_boat_attachment()


#-- Boat Attachment
func attach_to_boat(boat : Boat) -> void:
	if current_boat == boat:
		return

	current_boat = boat
	last_boat_transform = boat.global_transform


func detach_from_boat() -> void:
	current_boat = null


func follow_boat() -> void:
	if not is_instance_valid(current_boat):
		current_boat = null
		return

	#-- Calculate movement relative to boat
	var current_transform : Transform3D = current_boat.global_transform
	var local_position : Vector3 = (
		last_boat_transform.affine_inverse() * global_position
	)

	#-- Apply boat movement
	global_position = current_transform * local_position
	last_boat_transform = current_transform


func update_boat_attachment() -> void:
	var detected_boat : Boat = null

	#-- Check collisions from move_and_slide()
	for i : int in range(get_slide_collision_count()):
		var collision : KinematicCollision3D = get_slide_collision(i)
		var collider : Object = collision.get_collider()

		if collider is Boat and collision.get_normal().dot(Vector3.UP) > 0.7:
			detected_boat = collider as Boat
			break

	#-- Detach from previous boat
	if current_boat != null and current_boat != detected_boat:
		detach_from_boat()

	#-- Attach to detected boat
	if detected_boat != null and current_boat != detected_boat:
		attach_to_boat(detected_boat)

#--
func _apply_ladder() -> void:
	if !states.climbing: return
	
	#--
	velocity.x = 0
	velocity.z = 0
	
	#--
	if Input.is_action_pressed("Walk Forward"):
		velocity.y = walk_speed
	elif Input.is_action_just_pressed("Walk Backward"):
		velocity.y = -walk_speed
	else:
		velocity.y = 0
	
	#--
	move_and_slide()

#-- Movement Control
func enable_movement() -> void:
	movement_disabled = false


func disable_movement() -> void:
	movement_disabled = true


#-- Player
func is_local_player() -> bool:
	return true

func get_horizontal_velocity() -> Vector3:
	return velocity * Vector3(1, 0, 1)
