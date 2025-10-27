extends Control

func _ready():
	$CenterContainer/VBoxContainer/StartButton.grab_focus()

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
	AudioEffect

func _on_option_button_pressed() -> void:
	# fahad puts option menu here
	pass # Replace with function body.
	

func _on_quit_button_pressed() -> void:
	get_tree().quit()
