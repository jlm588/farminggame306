extends Control
class_name MainMenu
## MainMenu: Handles the title screen menu.
## - Start game
## - Open options menu
## - Quit game

## Options menu scene.
var OptionsScene := preload("res://scenes/Option.tscn")

## Sets up initial UI state and plays background audio.
func _ready():
	Input.set_custom_mouse_cursor(null)
	$CenterContainer/VBoxContainer/StartButton.grab_focus()
	$BackgroundNoise.play()

## Starts the game by loading the main gameplay scene.
func _on_start_button_pressed() -> void:
	# does it too quickly
	$Click.play()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

## Opens the options menu.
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
	
## Quits the game (reload on web, quit normally on desktop).
func _on_quit_button_pressed() -> void:
	$Click.play()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("location.reload();")
	else:
		get_tree().quit()
	
