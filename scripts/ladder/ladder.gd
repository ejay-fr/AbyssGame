class_name Ladder
extends Area3D

#-- Connections
func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		body.states.climbing = true


func _on_body_exited(body: Node3D) -> void:
	if body is Player:
		body.states.climbing = false
