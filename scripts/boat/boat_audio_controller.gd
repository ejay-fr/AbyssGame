class_name BoatAudioController
extends Node

#--
@export var boat : Boat
@export var boat_sounds : Node3D

#--
@export_category("Engine Audio Setup")
@export var min_engine_pitch : float = 0.75
@export var max_engine_pitch : float = 1.6
@export var max_engine_speed : float = 12.0
@export var pitch_smoothing : float = 2.0

#--
@export var min_engine_volume : float = -12.0
@export var max_engine_volume : float = 0.0
@export var volume_smoothing : float = 2.0

#--
@onready var engine_sound : AudioStreamPlayer3D = $"../boat_sounds/engine"

#-- GD Methods
func _ready() -> void:
	engine_sound.pitch_scale = min_engine_pitch
	engine_sound.volume_db = min_engine_volume
	engine_sound.play()

func _physics_process(delta: float) -> void:
	update_engine_audio(delta)

#-- Public Methods
func update_engine_audio(delta : float) -> void:
	var horizontal_velocoty : Vector2 = Vector2(boat.linear_velocity.x, boat.linear_velocity.z)
	var speed : float = horizontal_velocoty.length()
	
	#--
	var speed_ratio : float = clampf(
		speed / maxf(max_engine_speed, 0.01),
		0.0,
		1.0
	)
	
	#--
	var target_pitch : float = lerpf(min_engine_pitch, max_engine_pitch, speed_ratio)
	var target_volume : float = lerpf(min_engine_volume, max_engine_volume, speed_ratio)
	
	#--
	engine_sound.pitch_scale = lerpf(
		engine_sound.pitch_scale,
		target_pitch,
		1.0 - exp(-pitch_smoothing * delta)
	)
	engine_sound.volume_db = lerpf(
		engine_sound.volume_db,
		target_volume,
		1.0 - exp(-volume_smoothing * delta)
	)
