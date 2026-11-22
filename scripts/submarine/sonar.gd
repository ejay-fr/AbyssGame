
class_name Sonar
extends Node3D

#--
signal contact_detected(hit_point : Vector3, distance : float)

#--
@export var sonar_range : float = 100.0
@export var ray_count : int = 360
@export var ping_interval : float = 4.0
@export_flags_3d_physics var detection_mask : int = 1

#--
var ping_timer : float = 0.0

#--
func _physics_process(delta : float) -> void:
	ping_timer -= delta

	if ping_timer <= 0.0:
		ping()
		ping_timer = ping_interval


#--
func ping() -> void:
	var space : PhysicsDirectSpaceState3D = get_world_3d().direct_space_state

	#-- Exclude submarine
	var exclude : Array[RID] = []

	if get_parent() is CollisionObject3D:
		exclude.append(get_parent().get_rid())

	#-- Cast rays in every horizontal direction
	for i : int in range(ray_count):
		var angle : float = TAU * float(i) / float(ray_count)

		var direction : Vector3 = Vector3(
			sin(angle),
			0.0,
			cos(angle)
		)

		var end : Vector3 = global_position + direction * sonar_range

		var query : PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			global_position,
			end,
			detection_mask,
			exclude
		)

		var result : Dictionary = space.intersect_ray(query)

		if result.is_empty():
			continue

		var hit_point : Vector3 = result["position"]
		var distance : float = global_position.distance_to(hit_point)

		contact_detected.emit(hit_point, distance)
