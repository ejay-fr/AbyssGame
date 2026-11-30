@tool
extends OmniLight3D

#-- References
@onready var timer : Timer = $timer

#--
@export_category("Setup")
@export var first_color : Color = Color.RED
@export var second_color : Color = Color.GREEN
@export var change_time : float = 1.0

#-- Private Variables
var switched : bool

#-- GD Methods
func _ready() -> void:
	timer.wait_time = maxf(change_time, 0.001)
	timer.timeout.connect(change_color)
	
	#--
	light_color = first_color
	timer.start()

#-- Public Methods
func change_color() -> void:
	switched = not switched
	
	#--
	light_color = second_color if switched else first_color
	
	#--
	timer.wait_time = change_time
	timer.start()
