class_name BoatInputcontroller
extends Node

#--
signal rudder_changed(angle : float)
signal throttle_changed(value : float)

#-- Rudder
@export_category("Rudder")
@export var max_rudder_angle : float = 60.0
@export var rudder_rotation_speed : float = 20.0

#-- Throttle
@export_category("Throttle")
@export var throttle_change_speed : float = 0.5

#-- Private Variables
var target_rudder_angle : float = 0.0
var rudder_angle : float = 0.0
var target_throttle : float = 0.0
var throttle : float = 0.0

#-- GD Methods
func _physics_process(delta: float) -> void:
	update_rudder(delta)
	update_throttle(delta)

#-- Public Methods
func set_rudder_angle(angle : float) -> void:
	target_rudder_angle = clampf(angle, -max_rudder_angle, max_rudder_angle)

func set_throttle(value : float) -> void:
	target_throttle = clampf(value, -1.0, 1.0)

func update_rudder(delta : float) -> void:
	var previous_angle : float = rudder_angle
	
	#--
	rudder_angle = move_toward(rudder_angle, target_rudder_angle, rudder_rotation_speed * delta)
	
	#--
	if not is_equal_approx(previous_angle, rudder_angle):
		rudder_changed.emit(rudder_angle)

func update_throttle(delta : float) -> void:
	var previous_throttle : float = throttle
	
	#--
	throttle = move_toward(throttle, target_throttle, throttle_change_speed * delta)
	
	#--
	if not is_equal_approx(previous_throttle, throttle):
		throttle_changed.emit(throttle)

func reset_controls() -> void:
	target_rudder_angle = 0.0
	target_throttle = 0.0
