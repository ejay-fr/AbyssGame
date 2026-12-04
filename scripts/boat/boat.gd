
class_name Boat
extends RigidBody3D

#-- References
@onready var controls : BoatInputcontroller = $input_controller
@onready var buoyancy_controller : BuoyancyController = $buoyancy_controller

#-- Movement
@export_category("Boat Movement")
@export var engine_force : float = 1800.0
@export var reverse_force : float = 900.0
@export var steering_torque : float = 1200.0
@export var steering_reference_speed : float = 8.0

#-- Water Resistance
@export_category("Water Resistance")
@export var forward_drag : float = 1.0
@export var lateral_drag : float = 5.0
@export var angular_drag : float = 2.0

#-- Private Variables
var engine_on : bool = true
var local_player : Player


#-- GD Methods
func _ready() -> void:
	for node : Node3D in $boat_imp.get_children():
		if "Empty" in node.name:
			node.reparent($buoyancy_points)


func _physics_process(_delta : float) -> void:
	update_input()
	update_propulsion()
	update_steering()
	update_water_resistance()


#-- Public Methods
func update_input() -> void:
	if not is_instance_valid(local_player):
		return

	var propulsion_input : float = Input.get_axis(
		"Walk Backward",
		"Walk Forward"
	)

	var steering_input : float = Input.get_axis(
		"Walk Right",
		"Walk Left"
	)

	controls.set_throttle(propulsion_input)

	if absf(steering_input) > 0.01:
		controls.set_rudder_angle(
			steering_input * controls.max_rudder_angle
		)
	else:
		controls.set_rudder_angle(0.0)


func update_propulsion() -> void:
	if not engine_on:
		return

	var forward : Vector3 = -global_transform.basis.z
	var force : float = engine_force

	if controls.throttle < 0.0:
		force = reverse_force

	apply_central_force(
		forward * controls.throttle * force
	)


func update_steering() -> void:
	var forward : Vector3 = -global_transform.basis.z
	var forward_speed : float = linear_velocity.dot(forward)

	var rudder_input : float = sin(
		deg_to_rad(controls.rudder_angle)
	)

	var steering_effect : float = clampf(
		absf(forward_speed) / maxf(steering_reference_speed, 0.01),
		0.0,
		1.0
	)

	apply_torque(
		global_transform.basis.y *
		rudder_input *
		steering_effect *
		signf(forward_speed) *
		steering_torque
	)


func update_water_resistance() -> void:
	var local_velocity : Vector3 = (
		global_transform.basis.inverse() * linear_velocity
	)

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
	controls.set_throttle(0.0)
