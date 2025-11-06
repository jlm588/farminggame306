extends Control

func _ready():
	
	$AudioOptions/VBoxContainer/MasterSlider.value = db_to_linear(AudioServer.get_bus_volume_db(0))
	$AudioOptions/VBoxContainer/SFXSlider.value = db_to_linear(AudioServer.get_bus_volume_db(1))
	$AudioOptions/VBoxContainer/MusicSlider.value = db_to_linear(AudioServer.get_bus_volume_db(2))

	
	if has_node("SFXPlayer"):
		$SFXPlayer.play()
	if has_node("MusicPlayer"):
		$MusicPlayer.play()

func _on_master_slider_value_changed(value):
	AudioServer.set_bus_volume_db(0, linear_to_db(value))

func _on_sfx_slider_value_changed(value):
	AudioServer.set_bus_volume_db(1, linear_to_db(value))
	if has_node("SFXPlayer"):
		$SFXPlayer.play()

func _on_music_slider_value_changed(value):
	AudioServer.set_bus_volume_db(2, linear_to_db(value))


func _on_confirm_pressed() -> void:
	print("Sound Applied, Returning to main menu")
	AudioServer.set_bus_volume_db(0, linear_to_db($AudioOptions/VBoxContainer/MasterSlider.value))
	AudioServer.set_bus_volume_db(1, linear_to_db($AudioOptions/VBoxContainer/SFXSlider.value))
	AudioServer.set_bus_volume_db(2, linear_to_db($AudioOptions/VBoxContainer/MusicSlider.value))

	get_tree().change_scene_to_file("res://Main.tscn")
