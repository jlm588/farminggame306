extends Control
class_name OptionsMenu

signal closed(applied: bool)  

@onready var sfx:= $CenterContainer/VBoxContainer/SFXSlider
@onready var music:= $CenterContainer/VBoxContainer/MusicSlider
@onready var confirm:= $CenterContainer/VBoxContainer/confirm

const BUS_SFX := "SFX"
const BUS_MUSIC  := "Music"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	_load_from_buses()


	sfx.value_changed.connect(func(v):
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_SFX), linear_to_db(v))
	)
	music.value_changed.connect(func(v):
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_MUSIC), linear_to_db(v))
	)

	confirm.pressed.connect(func():
		$Click.play()
		closed.emit(true)
		queue_free()
	)

func _load_from_buses() -> void:
	sfx.value    = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(BUS_SFX)))
	music.value  = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(BUS_MUSIC)))
