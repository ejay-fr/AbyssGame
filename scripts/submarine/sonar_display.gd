
class_name SonarDisplay
extends Control

#--
@export var sonar : Sonar
@export var display_radius : float = 150.0
@export var radar_range : float = 100.0
@export var dot_size : float = 5.0

#--
func _process(_delta : float) -> void:
	queue_redraw()


#--
func _draw() -> void:
	if sonar == null:
		return

	var center : Vector2 = size * 0.5

	#-- Background
	draw_circle(center, display_radius, Color(0.01, 0.08, 0.06))

	#-- Range rings
	for i : int in range(1, 5):
		draw_arc(
			center,
			display_radius * float(i) / 4.0,
			0.0,
			TAU,
			128,
			Color(0.1, 0.4, 0.3),
			1.0
		)

	#-- Sweep line
	var local_direction : Vector3 = sonar.raycast.transform.basis * Vector3.FORWARD

	var sweep : Vector2 = Vector2(
		local_direction.x,
		local_direction.z
	).normalized()

	draw_line(
		center,
		center + sweep * display_radius,
		Color.GREEN,
		2.0
	)

	#-- Hit dot
	if sonar.raycast.is_colliding():
		var hit_point : Vector3 = sonar.raycast.get_collision_point()
		var local_hit : Vector3 = sonar.to_local(hit_point)

		var offset : Vector2 = Vector2(
			local_hit.x,
			local_hit.z
		)

		offset *= display_radius / maxf(radar_range, 0.001)

		if offset.length() <= display_radius:
			draw_circle(
				center + offset,
				dot_size,
				Color.RED
			)

	#-- Submarine
	draw_circle(center, 5.0, Color.GREEN)
