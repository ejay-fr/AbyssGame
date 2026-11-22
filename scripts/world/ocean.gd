class_name Ocean
extends Node3D

#--
@export_category("References")
@export var target : Node3D
@export var ocean_material : ShaderMaterial

#--
@export_category("Ocean")
@export var tile_Size : float = 64.0
@export var render_distance : int = 3

#--
@export_category("LOD")
@export var high_lod : int = 64
@export var mid_lod : int = 32
@export var low_lod : int = 8

#-- Private Variables
var tiles : Dictionary = {}
var current_chunk : Vector2i = Vector2i.ZERO

#--
var ocean_time : float = 0.0
var wave_height : float = 0.0
var wave_length : float = 0.0
var wave_speed : float =  0.0
var steepness : float = 0.0

#-- GD Methods
func _ready() -> void:
	if target == null: return
	
	#--
	current_chunk = get_target_chunk()
	update_tiles()

func _process(delta: float) -> void:
	if target == null: return
	
	#--
	ocean_time += delta
	
	#--
	ocean_material.set_shader_parameter("ocean_time", ocean_time)
	
	wave_height = ocean_material.get_shader_parameter("wave_height")
	wave_length = ocean_material.get_shader_parameter("wave_length")
	wave_speed = ocean_material.get_shader_parameter("wave_speed")
	steepness = ocean_material.get_shader_parameter("steepness")
	
	#--
	var new_chunk : Vector2i = get_target_chunk()
	if new_chunk != current_chunk:
		current_chunk = new_chunk
		update_tiles()

#-- Public Methods
func update_tiles() -> void:
	var required : Dictionary = {}
	
	#--
	for x : int in range(-render_distance, render_distance + 1):
		for z : int in range(-render_distance, render_distance + 1):
			var coord : Vector2i = current_chunk + Vector2i(x, z)
			var distance : int = maxi(abs(x), abs(z))
			var lod : int = get_lod(distance)
			
			#--
			required[coord] = true
			
			#--
			if not tiles.has(coord):
				create_tile(coord, lod)
			elif tiles[coord].lod != lod:
				update_tile_lod(coord, lod)
		
	#--
	for coord : Vector2i in tiles.keys():
		if not required.has(coord):
			tiles[coord].node.queue_free()
			tiles.erase(coord)

func create_tile(coord : Vector2i, lod : int) -> void:
	var mesh_instance : MeshInstance3D = MeshInstance3D.new()
	
	#--
	mesh_instance.name = "Ocean_%s_%s" % [coord.x, coord.y]
	mesh_instance.mesh = create_mesh(lod)
	mesh_instance.material_override = ocean_material
	
	#--
	mesh_instance.position = Vector3((coord.x + 0.5) * tile_Size, 0.0, (coord.y + 0.5) * tile_Size)
	
	#--
	add_child(mesh_instance)
	tiles[coord] = {
		"node" : mesh_instance,
		"lod" : lod
	}

func update_tile_lod(coord : Vector2i, lod : int) -> void:
	var tile : Dictionary = tiles[coord]
	var mesh_instance : MeshInstance3D = tile.node
	
	#--
	mesh_instance.mesh = create_mesh(lod)
	tile.lod = lod

func create_mesh(resolution : int) -> Mesh:
	var new_mesh : Mesh = PlaneMesh.new()
	
	new_mesh.size = Vector2(tile_Size + 2.0, tile_Size + 2.0)
	new_mesh.subdivide_width = resolution - 1
	new_mesh.subdivide_depth = resolution - 1
	
	#--
	return new_mesh

#-- Getter Methods
func get_lod(distance : int) -> int:
	if distance == 0:
		return high_lod
	if distance == 1:
		return mid_lod
	
	#--
	return low_lod

func get_target_chunk() -> Vector2i:
	var pos : Vector3 = target.global_position
	
	#--
	return Vector2i(floori(pos.x / tile_Size), floori(pos.z / tile_Size))

#--
func get_wave_displacement(pos : Vector2) -> Vector3:
	var displacement : Vector3 = Vector3.ZERO

	displacement += calculate_wave(
		pos, Vector2(1.0, 0.25),
		wave_height, wave_length,
		wave_speed, steepness
	)

	displacement += calculate_wave(
		pos, Vector2(-0.35, 1.0),
		wave_height * 0.55,
		wave_length * 0.65,
		wave_speed * 1.25,
		steepness * 0.6
	)

	displacement += calculate_wave(
		pos, Vector2(0.75, -0.45),
		wave_height * 0.25,
		wave_length * 0.4,
		wave_speed * 1.6,
		steepness * 0.3
	)

	return displacement


func calculate_wave(
	pos : Vector2,
	direction : Vector2,
	amplitude : float,
	wavelength : float,
	speed : float,
	steep : float
) -> Vector3:
	direction = direction.normalized()

	var k : float = TAU / wavelength
	var phase : float = k * direction.dot(pos) - ocean_time * speed

	return Vector3(
		direction.x * steep * amplitude * cos(phase),
		amplitude * sin(phase),
		direction.y * steep * amplitude * cos(phase)
	)


#-- Accurate height at world X/Z
func get_wave_height(world_position : Vector3) -> float:
	var target_pos : Vector2 = Vector2(
		world_position.x,
		world_position.z
	)

	var original_pos : Vector2 = target_pos

	#-- Undo horizontal Gerstner displacement
	for i : int in range(5):
		var displacement : Vector3 = get_wave_displacement(original_pos)

		original_pos = target_pos - Vector2(
			displacement.x,
			displacement.z
		)

	var final_displacement : Vector3 = get_wave_displacement(original_pos)

	return global_position.y + final_displacement.y
