
class_name BuoyancyController
extends Node

@export var ocean : Ocean
@export var buoyancy_points : Node3D

#-- Buoyancy
@export var buoyancy_strength : float = 1.8
@export var submerge_depth : float = 2.0

#-- Damping
@export var vertical_drag : float = 1.5
@export var horizontal_drag : float = 0.3

#-- Safety
@export var max_force_multiplier : float = 3.0

@onready var affected_node : RigidBody3D = get_parent()


func _physics_process(delta : float) -> void:
	if ocean == null or buoyancy_points == null:
		return

	if delta <= 0.0:
		return

	var points : Array[Node] = buoyancy_points.get_children()

	if points.is_empty():
		return

	var gravity : float = float(
		ProjectSettings.get_setting("physics/3d/default_gravity")
	)

	var point_count : float = float(points.size())

	var max_point_force : float = (
		affected_node.mass *
		gravity *
		max_force_multiplier /
		point_count
	)

	var base_point_force : float = (
		affected_node.mass *
		gravity *
		buoyancy_strength /
		point_count
	)

	for point : Node in points:
		if not point is Node3D:
			continue

		var marker : Node3D = point as Node3D

		var water_height : float = ocean.get_wave_height(
			marker.global_position
		)

		if not is_finite(water_height):
			continue

		var depth : float = water_height - marker.global_position.y

		if depth <= 0.0:
			continue

		var submersion : float = clampf(
			depth / maxf(submerge_depth, 0.01),
			0.0,
			1.0
		)

		var offset : Vector3 = (
			marker.global_position -
			affected_node.global_position
		)

		var point_velocity : Vector3 = (
			affected_node.linear_velocity +
			affected_node.angular_velocity.cross(offset)
		)

		#-- Buoyancy
		var buoyancy_force : Vector3 = (
			Vector3.UP *
			base_point_force *
			submersion
		)

		#-- Damping
		var damping : Vector3 = Vector3(
			-point_velocity.x * horizontal_drag,
			-point_velocity.y * vertical_drag,
			-point_velocity.z * horizontal_drag
		)

		damping *= affected_node.mass * submersion / point_count

		#-- Limit force
		var total_force : Vector3 = buoyancy_force + damping

		if total_force.length() > max_point_force:
			total_force = total_force.normalized() * max_point_force

		if total_force.is_finite():
			affected_node.apply_force(total_force, offset)
