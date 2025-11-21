extends Control
class_name OptionsMenu

## OptionsMenu: Adjusts SFX and Music volume.

## Emitted when the user confirms settings
signal closed(applied: bool)  

## SFX volume slider → bus "SFX"
@onready var sfx:= $CenterContainer/VBoxContainer/SFXSlider
## Music volume slider → bus "Music"
@onready var music:= $CenterContainer/VBoxContainer/MusicSlider
## Button to confirm changes.
@onready var confirm:= $CenterContainer/VBoxContainer/confirm

const BUS_SFX := "SFX"
const BUS_MUSIC  := "Music"

## Initializes sliders based on current AudioServer values.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	_load_from_buses()
	# SFX slider
	sfx.value_changed.connect(func(v):
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_SFX), linear_to_db(v))
	)
	# Music slider
	music.value_changed.connect(func(v):
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_MUSIC), linear_to_db(v))
	)
	# Confirm button
	confirm.pressed.connect(func():
		$Click.play()
		closed.emit(true)
		queue_free()
	)
	
## Loads slider positions from AudioServer.
func _load_from_buses() -> void:
	sfx.value    = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(BUS_SFX)))
	music.value  = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(BUS_MUSIC)))
