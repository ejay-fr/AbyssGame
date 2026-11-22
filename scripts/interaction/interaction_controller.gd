class_name InteractionController
extends Node

#--
@export var player : Player
@export var interact_ray : RayCast3D

#--GD Methods
func _process(_delta: float) -> void:
	if not player.is_local_player(): return
	
	#--
	if interact_ray.is_colliding():
		var collider = interact_ray.get_collider()
		
		#--
		if collider is Interactable:
			if Input.is_action_just_pressed(collider.interact_action):
				collider.interact(player)
