extends Control
class_name PauseMenu
## PauseMenu: UI used when the player pauses gameplay.

## Emitted whenever Resume button is pressed.
signal resume_requested
## Emitted whenever Options button is pressed.
signal options_requested

@onready var resume_btn: Button = $CenterContainer/VBoxContainer/ResumeButton
@onready var options_btn: Button = $CenterContainer/VBoxContainer/OptionButton
@onready var quit_btn: Button = $CenterContainer/VBoxContainer/QuitButton
@onready var background = $Background

func _ready() -> void:
	visible = false

## Shows the menu on top of gameplay.
func open() -> void:
	visible = true

## Hides the menu.
func close() -> void:
	visible = false

## Resume button logic.
func _on_resume_button_pressed() -> void:
	$Click.play()
	resume_requested.emit()

## Options button logic.
func _on_option_button_pressed() -> void:
	$Click.play()
	options_requested.emit()

## Quit to desktop or reload in web mode.
func _on_quit_button_pressed() -> void:
	$Click.play()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("location.reload();")
	else:
		get_tree().quit()
