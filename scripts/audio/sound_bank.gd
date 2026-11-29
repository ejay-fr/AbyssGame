class_name SoundBank
extends Node

#--
@export_category("Setup")
@export var sounds : Array[AudioStream]
@export var bus_name : String = "SFX"

#--
func play_random() -> void:
	if sounds.is_empty():
		return
	
	#--
	var stream : AudioStream = sounds.pick_random()
	var new_audio_player : AudioStreamPlayer = AudioStreamPlayer.new()
	
	#--
	add_child(new_audio_player)
	new_audio_player.bus = bus_name
	new_audio_player.stream = stream
	new_audio_player.play()
	new_audio_player.finished.connect(_on_finished.bind(new_audio_player))

#-- Connections
func _on_finished(stream_player : AudioStreamPlayer) -> void:
	stream_player.queue_free()
