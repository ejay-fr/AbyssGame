class_name PlayerModelController
extends Node3D

#--
@export var player : Player
@export var replicator : FusionSharedReplicator

#--
@onready var animation_tree : AnimationTree = $AnimationTree

#--
@export var current_state : String = "locomotion"
@export var blend_amount : float = 0.0

#--
var playback : AnimationNodeStateMachinePlayback
var last_state : String = ""

#--
func _ready() -> void:
	animation_tree.active = true

	playback = animation_tree.get("parameters/playback")
	playback.start("locomotion")

	if replicator.has_authority():
		hide()


#--
func _process(_delta : float) -> void:
	if replicator.has_authority():
		_update_animation_state()

	#-- Apply animation on every client
	if current_state != last_state:
		last_state = current_state
		playback.travel(current_state)

	animation_tree.set(
		"parameters/locomotion/blend_position",
		blend_amount
	)


#--
func _update_animation_state() -> void:
	if Input.is_action_pressed("Crouch"):
		current_state = "crouch"
	elif not player.is_on_floor():
		current_state = "jump"
	else:
		current_state = "locomotion"

	#-- Horizontal movement speed
	var speed : float = Vector2(
		player.velocity.x,
		player.velocity.z
	).length()

	#-- Idle / Walk / Sprint
	blend_amount = clampf(speed / 8.0, 0.0, 1.0)
