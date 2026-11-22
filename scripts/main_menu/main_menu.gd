extends Control

#-- Variables
@export var menus : Array[TabContainer] #--todo make a menu class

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
	get_tree().change_scene_to_file("res://scenes/test.tscn")


func _on_coop_pressed() -> void:
	show_menu("multiplayer")
