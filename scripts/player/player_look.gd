
class_name PlayerLook
extends Node3D

#--
@export_category("Setup")
@export var player : Player

#--
@onready var camera : Camera3D = $camera_bob/camera

#--
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event : InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return

	#--
	if event is InputEventMouseMotion:
		var delta : Vector2 = -event.relative * 0.001

		#--
		player.rotate_y(delta.x)
		rotate_x(delta.y)


func _process(_delta : float) -> void:
	#--
	if Input.is_action_just_pressed("Pause"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	#--
	rotation_degrees.x = clampf(
		rotation_degrees.x,
		-90.0,
		90.0
	)
