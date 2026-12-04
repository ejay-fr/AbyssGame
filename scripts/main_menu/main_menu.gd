extends Node

#-- Variables
@export var menus : Array[TabContainer] #--todo make a menu class

#--
@onready var menu_music : AudioStreamPlayer = $menu_music
@onready var anim_player : AnimationPlayer = $anim_player

#-- GD Methods
func _ready() -> void:
	menu_music.volume_db = -80.0
	menu_music.play()
	anim_player.play("startup")

#-- Methods
func show_menu(menu_name : String) -> void:
	var menu : TabContainer = _get_menu(menu_name)
	if not is_instance_valid(menu): return
	
	#--
	hide_all_menus()
	
	#--
	menu.show()

func hide_menu(menu_name : String) -> void:
	var menu : TabContainer = _get_menu(menu_name)
	if not is_instance_valid(menu): return
	
	#--
	menu.hide()

func hide_all_menus() -> void:
	for menu in menus:
		menu.hide()

#-- Private Methods
func _get_menu(menu_name : String) -> TabContainer:
	for menu in menus:
		if menu.name == menu_name:
			return menu
	
	#--
	return null

#-- Connections
func _on_play_pressed() -> void:
	show_menu("play")
	#-- move this
	get_tree().change_scene_to_file("res://assets/maps/demo/demo_intro.tscn")


func _on_coop_pressed() -> void:
	show_menu("multiplayer")
