extends RichTextLabel

@export var poo : LineEdit
@export var sound : AudioStreamPlayer

#--
func _ready() -> void:
	if NetworkManager.active:
		NetworkManager.network_events.register_event("chat_message", _on_chat_message)
	
		%send_message.pressed.connect(func():
			NetworkManager.network_events.fire_server("chat_message", [poo.text])
		)

func _on_chat_message(user : User, message : String) -> void:
	sound.play()
	append_text("\n[%s]: %s" %[user.display_name, message])
