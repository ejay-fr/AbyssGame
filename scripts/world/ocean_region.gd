
@tool
class_name OceanRegion
extends Node3D

#-- Region
@export_category("Region")
@export var region_size : Vector2 = Vector2(100.0, 100.0):
	set(value):
		region_size = value
		update_visualization()

@export_range(0.0, 1.0) var wave_strength : float = 0.2
@export_range(0.0, 100.0) var blend_distance : float = 20.0

#-- Visualization
@export_category("Visualization")
@export var show_region : bool = true:
	set(value):
		show_region = value
		update_visualization()

@export var visualization_height : float = 5.0

#-- Private Variables
var visualization : MeshInstance3D


#-- GD Methods
func _ready() -> void:
	if Engine.is_editor_hint():
		update_visualization()


func _exit_tree() -> void:
	if is_instance_valid(visualization):
		visualization.queue_free()


#-- Public Methods
func get_wave_strength(world_position : Vector3) -> float:
	var local_position : Vector3 = to_local(world_position)

	var half_size : Vector2 = region_size * 0.5

	var distance_x : float = absf(local_position.x) - half_size.x
	var distance_z : float = absf(local_position.z) - half_size.y

	var distance : float = maxf(distance_x, distance_z)

	var blend : float = smoothstep(
		-blend_distance,
		0.0,
		distance
	)

	return lerpf(wave_strength, 1.0, blend)


func update_visualization() -> void:
	if not is_inside_tree():
		return

	if not Engine.is_editor_hint():
		return

	if not is_instance_valid(visualization):
		visualization = MeshInstance3D.new()
		visualization.name = "RegionVisualization"
		add_child(visualization)

	var box : BoxMesh = BoxMesh.new()

	box.size = Vector3(
		region_size.x,
		visualization_height,
		region_size.y
	)

	var material : StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = Color(0.1, 0.7, 1.0, 0.15)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.no_depth_test = true

	box.material = material

	visualization.mesh = box
	visualization.visible = show_region
