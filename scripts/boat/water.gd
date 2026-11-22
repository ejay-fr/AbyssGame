class_name Water
extends MeshInstance3D

#--
@export var camera : Camera3D

#--
var wave_height : float
var wave_scale : float
var wave_speed : float

var edge_fade : float
var wave_fade_start : float
var wave_fade_end : float

#--
var shader_material : ShaderMaterial
var wave_time : float = 0.0


#--
func _ready() -> void:
	shader_material = material_override as ShaderMaterial

	if shader_material == null:
		shader_material = get_active_material(0) as ShaderMaterial

	if shader_material == null:
		push_error("Water requires a ShaderMaterial.")
		set_process(false)
		return

	#-- Wave parameters
	wave_height = shader_material.get_shader_parameter("wave_height")
	wave_scale = shader_material.get_shader_parameter("wave_scale")
	wave_speed = shader_material.get_shader_parameter("wave_speed")

	#-- Fade parameters
	edge_fade = shader_material.get_shader_parameter("edge_fade")
	wave_fade_start = shader_material.get_shader_parameter("wave_fade_start")
	wave_fade_end = shader_material.get_shader_parameter("wave_fade_end")


#--
func _process(delta : float) -> void:
	wave_time += delta

	if shader_material != null:
		shader_material.set_shader_parameter("wave_time", wave_time)


#--
func get_wave_height(world_pos : Vector3) -> float:
	var local_pos : Vector3 = to_local(world_pos)

	#-- PlaneMesh dimensions
	var plane : PlaneMesh = mesh as PlaneMesh

	if plane == null:
		return global_position.y

	var plane_size : Vector2 = plane.size

	#-- Convert local position to UV
	var uv : Vector2 = Vector2(
		local_pos.x / plane_size.x + 0.5,
		local_pos.z / plane_size.y + 0.5
	)

	#-- Edge fading
	var edge_distance : Vector2 = Vector2(
		min(uv.x, 1.0 - uv.x),
		min(uv.y, 1.0 - uv.y)
	)

	var edge_factor : float = smoothstep(
		0.0,
		edge_fade,
		min(edge_distance.x, edge_distance.y)
	)

	#-- Camera distance fading
	var distance_factor : float = 1.0

	if camera != null:
		var camera_distance : float = world_pos.distance_to(camera.global_position)

		distance_factor = 1.0 - smoothstep(
			wave_fade_start,
			wave_fade_end,
			camera_distance
		)

	#-- Wave calculation
	var pos : Vector2 = Vector2(world_pos.x, world_pos.z)

	var wave1 : float = sin(
		pos.x * wave_scale + wave_time * wave_speed
	)

	var wave2 : float = sin(
		pos.y * wave_scale * 0.7 + wave_time * wave_speed * 0.65
	)

	var wave3 : float = sin(
		pos.dot(Vector2(0.6, 0.8)) * wave_scale * 0.5
		- wave_time * wave_speed * 0.8
	)

	var wave : float = (
		wave1 * 0.45 +
		wave2 * 0.35 +
		wave3 * 0.2
	)

	#-- Final displacement
	var displacement : float = (
		wave *
		wave_height *
		edge_factor *
		distance_factor
	)

	return global_position.y + displacement
