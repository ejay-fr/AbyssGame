class_name Interactable
extends CollisionObject3D

#--
@warning_ignore("unused_signal")
signal interacted(player : Player)

#--
@export_category("Setup")
@export var show_prompt_message : bool = true
@export var prompt_message : String = "Interact"
@export var interact_action : String = "Interact"

#--
@warning_ignore("unused_parameter")
func interact(player : Player) -> void: pass
