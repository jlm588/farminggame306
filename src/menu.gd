extends Control
var OptionsScene := preload("res://scenes/Option.tscn")

func _ready():
	$CenterContainer/VBoxContainer/StartButton.grab_focus()
	$BackgroundNoise.play()

func _on_start_button_pressed() -> void:
	# does it too quickly
	$Click.play()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_option_button_pressed() -> void:
	$Click.play()
	var opt := OptionsScene.instantiate()
	$MenuOpen.play()
	opt.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	add_child(opt)  
	opt.z_index = 999             
	opt.closed.connect(func(_applied: bool):
		$MenuClose.play()
		opt.queue_free()
	)

func _on_quit_button_pressed() -> void:
	$Click.play()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("location.reload();")
	else:
		get_tree().quit()
	
