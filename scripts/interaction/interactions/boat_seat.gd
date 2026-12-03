
class_name BoatSeat
extends Interactable

#-- References
@export var boat : Boat

#--
var occupied : bool = false
var local_player : Player
var entering : bool = false


#-- GD Methods
func _process(_delta : float) -> void:
	if not Input.is_action_just_pressed("Sprint"):
		return

	if not is_instance_valid(local_player):
		return

	if local_player.current_boat == boat:
		leave_seat()


#-- Interaction
func interact(player : Player) -> void:
	if not player.is_local_player():
		return

	if occupied or entering:
		return
	
	#--
	print("interacted with seat")
	
	#--
	local_player = player
	entering = true

	#--
	enter_seat()


#-- Public Methods
func enter_seat() -> void:
	if not is_instance_valid(local_player):
		entering = false
		return

	#--
	occupied = true
	entering = false

	#--
	var player : Player = local_player

	player.disable_movement()
	player.attach_to_boat(boat)
	player.velocity = Vector3.ZERO

	#-- Enable boat controls
	boat.set_driver(player)

	#-- Move player into seat
	var tween : Tween = get_tree().create_tween()
	tween.tween_property(
		player,
		"global_position",
		global_position,
		0.5
	)


func leave_seat() -> void:
	if not is_instance_valid(local_player):
		return

	#--
	var player : Player = local_player

	#-- Disable boat controls
	boat.remove_driver()

	#-- Detach player
	player.detach_from_boat()
	player.enable_movement()
	player.global_position = global_position

	#-- Reset seat
	occupied = false
	entering = false
	local_player = null
