class_name GameWorld
extends Node3D

#--
@onready var ocean : Ocean = $ocean
@onready var player : Player = $player

#--
func _ready() -> void:
	ocean.target = player
	player.game_world = self
	player.swimming_controller.ocean = ocean
