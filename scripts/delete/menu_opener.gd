extends Area3D

#--
@onready var menu : Control = $menu

#--
func _ready() -> void:
	menu.hide()


#--
func _on_body_entered(body : Node3D) -> void:
	if body is Player:
		print(body.name, "entered bitch")
		if body.replicator.has_authority():
			menu.show()


#--
func _on_body_exited(body : Node3D) -> void:
	if body is Player:
		if body.replicator.has_authority():
			menu.hide()
