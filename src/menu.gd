extends Control
@onready var click = $AudioStreamPlayer2D


func _ready():
	$CenterContainer/VBoxContainer/StartButton.grab_focus()
	$BackgroundNoise.play()

func _on_start_button_pressed() -> void:
	# does it too quickly
	$Click.play()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_option_button_pressed() -> void:
	$Click.play()
	# fahad puts option menu here
	pass # Replace with function body.

func _on_quit_button_pressed() -> void:
	$Click.play()
	get_tree().quit()
