class_name GameWorld
extends Node3D

#-- References
@onready var player : Player = $player

#--
const FOG_NORMAL_DENSITY : float = 0.0688
const FOG_WATER_DENSITY : float = 0.1075

const WATER_ALBEDO : Color = 0x282c30
const WATER_EMISSION : Color = 0x081011

#--
@export var ocean : Ocean
@export var environment : WorldEnvironment

#--
var boat : Boat
var original_fog_albedo : Color
var original_fog_emission : Color

#--
func _ready() -> void:
	for other in $map.get_children():
		if other is Boat:
			boat = other
			break
	
	environment.environment.volumetric_fog_enabled = true
	
	#--
	ocean.target = player
	player.game_world = self
	player.swimming_controller.ocean = ocean
	
	#--
	original_fog_albedo = environment.environment.volumetric_fog_albedo
	original_fog_emission = environment.environment.volumetric_fog_emission
	environment.environment.volumetric_fog_density = FOG_NORMAL_DENSITY
	
	#--
	boat.buoyancy_controller.ocean = ocean
	
	#--
	player.swimming_controller.entered.connect(func(_p) -> void:
		print("player in water")
	)
	player.swimming_controller.exited.connect(func() -> void:
		print("player exited")
	)
	
	player.swimming_controller.camera_submerged.connect(func() -> void:
		environment.environment.volumetric_fog_density = FOG_WATER_DENSITY
		environment.environment.volumetric_fog_albedo = WATER_ALBEDO
		environment.environment.volumetric_fog_emission = WATER_EMISSION
		player.swimming_controller.no_gear_effect.show()
	)
	
	player.swimming_controller.camera_surfaced.connect(func() -> void:
		environment.environment.volumetric_fog_density = FOG_NORMAL_DENSITY
		environment.environment.volumetric_fog_albedo = original_fog_albedo
		environment.environment.volumetric_fog_emission = original_fog_emission
		player.swimming_controller.no_gear_effect.hide()
	)
