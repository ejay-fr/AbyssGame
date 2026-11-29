extends Node

#-- References
@onready var PIXELATION_SCENE : PackedScene = preload("res://globals/pixelation/pixelation.tscn")

#--
var _rect : ColorRect

#--
func _ready() -> void:
	_rect = PIXELATION_SCENE.instantiate()
	
	#--
	add_child(_rect)
