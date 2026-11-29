class_name GameWorld
extends Node3D

#--
const FOG_NORMAL_DENSITY : float = 0.0688
const FOG_WATER_DENSITY : float = 0.1075

#--
@onready var ocean : Ocean = $intro_map/ocean
@onready var player : Player = $player
@onready var environment : WorldEnvironment = $WorldEnvironment

#--
func _ready() -> void:
	ocean.target = player
	player.game_world = self
	player.swimming_controller.ocean = ocean
	
	#--
	environment.environment.volumetric_fog_density = FOG_NORMAL_DENSITY
	
	#--
	player.swimming_controller.entered.connect(func(_p) -> void:
		print("player in water")
	)
	player.swimming_controller.exited.connect(func() -> void:
		print("player exited")
	)
	
	player.swimming_controller.camera_submerged.connect(func() -> void:
		environment.environment.volumetric_fog_density = FOG_WATER_DENSITY
	)
	
	player.swimming_controller.camera_surfaced.connect(func() -> void:
		environment.environment.volumetric_fog_density = FOG_NORMAL_DENSITY
	)
