extends Control
class_name PauseMenu

signal resume_requested
signal options_requested

@onready var resume_btn: Button = $CenterContainer/VBoxContainer/ResumeButton
@onready var options_btn: Button = $CenterContainer/VBoxContainer/OptionButton
@onready var quit_btn: Button = $CenterContainer/VBoxContainer/QuitButton
@onready var background = $Background

func _ready() -> void:
	visible = false

func open() -> void:
	visible = true

func close() -> void:
	visible = false

func _on_resume_button_pressed() -> void:
	$Click.play()
	resume_requested.emit()

func _on_option_button_pressed() -> void:
	$Click.play()
	options_requested.emit()

func _on_quit_button_pressed() -> void:
	$Click.play()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("location.reload();")
	else:
		get_tree().quit()
