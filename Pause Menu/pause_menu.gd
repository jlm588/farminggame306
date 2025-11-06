extends Control

func _ready():
	visible = false
	$AnimationPlayer.play("RESET")

# --- Core pause control ---
func pause():
	get_tree().paused = true
	visible = true
	$AnimationPlayer.play("blur")

func resume():
	get_tree().paused = false
	visible = false
	$AnimationPlayer.play_backwards("blur")

func toggle_pause():
	if Input.is_action_just_pressed("esc"):
		if visible:
			resume()
		else:
			pause()

# --- Button actions ---
func _on_resume_pressed():
	resume()

func _on_options_menu_pressed():
	get_tree().change_scene_to_file("res://Options_menu.tscn")
	 

func _on_main_menu_pressed():
	resume()
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _on_quit_pressed():
	get_tree().quit()

# --- Input detection ---
func _process(_delta):
	toggle_pause()
