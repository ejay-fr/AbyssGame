@tool
class_name Rope
extends Node3D

#-- References
@onready var mesh_instance : MeshInstance3D = $mesh

#--
@export_category("Setup")
@export var point_a : Node3D
@export var point_b : Node3D

#--
@export_category("Settings")
@export var thickness : float = 2
@export var line_material : Material

#-- Private
var thickness_modifier : float = 0.0025
var cylinder : CylinderMesh

#-- GD Methods
func _ready() -> void:
	cylinder = CylinderMesh.new()
	
	#--
	cylinder.radial_segments = 6
	cylinder.top_radius = thickness
	cylinder.bottom_radius = thickness
	
	#--
	mesh_instance.mesh = cylinder
	mesh_instance.material_override = line_material

func _process(_delta: float) -> void:
	if point_a == null or point_b == null:
		visible = false
		return
	
	#--
	var start : Vector3 = point_a.global_position
	var end : Vector3 = point_b.global_position
	var direction : Vector3 = end - start
	var distance : float = direction.length()
	
	#--
	if distance < 0.001:
		visible = false
		return
	
	#--
	visible = true
	
	#--
	global_position =  (start + end) * 0.5
	global_basis = Basis(Quaternion(Vector3.UP, direction.normalized()))
	
	#--
	cylinder.height = distance
	cylinder.top_radius = thickness
	cylinder.bottom_radius = thickness
