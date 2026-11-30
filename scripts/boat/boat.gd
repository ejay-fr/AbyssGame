
class_name Boat
extends RigidBody3D

#-- Movement
@export_category("Boat Movement")
@export var engine_force : float = 1800.0
@export var reverse_force : float = 900.0
@export var steering_torque : float = 1200.0

#-- Water resistance
@export_category("Water Resistance")
@export var forward_drag : float = 1.0
@export var lateral_drag : float = 5.0
@export var angular_drag : float = 2.0

#--
var engine_on : bool = true
var propulsion : float = 0.0
var torque : float = 0.0
var local_player : Player


#--
func _ready() -> void:
	for node : Node3D in $boat_imp.get_children():
		if "Empty" in node.name:
			node.reparent($buoyancy_points)

func _physics_process(_delta : float) -> void:
	if is_instance_valid(local_player):
		propulsion = Input.get_axis("Walk Backward", "Walk Forward")
		torque = Input.get_axis("Walk Right", "Walk Left")
	else:
		propulsion = 0.0
		torque = 0.0

	#-- Forward direction
	var forward : Vector3 = -global_transform.basis.z

	#-- Engine propulsion
	var force : float = (
		engine_force if propulsion >= 0.0
		else reverse_force
	)

	apply_central_force(forward * propulsion * force)
	apply_torque(Vector3.UP * torque * steering_torque)

	#-- Water resistance
	var local_velocity : Vector3 = global_transform.basis.inverse() * linear_velocity

	var drag : Vector3 = Vector3(
		-local_velocity.x * lateral_drag,
		0.0,
		-local_velocity.z * forward_drag
	)

	apply_central_force(global_transform.basis * drag)
	apply_torque(-angular_velocity * angular_drag)


#-- Driver
func set_driver(player : Player) -> void:
	local_player = player


func remove_driver() -> void:
	local_player = null
	propulsion = 0.0
	torque = 0.0
