extends Control
class_name Main

## Main: High-level UI controller for the gameplay scene.
##
## This node coordinates:
## - Player tool selection
## - Seed selection UI
## - Money display 
## - Weather label updates
## - Pause menu and options menu interactions
## - Store opening


## References to UI subnodes and gameplay controller.
@onready var field_root = $FieldRoot
@onready var tool_system: ToolSystem = $ToolSystem
@onready var seed_bag: SeedBag = $SeedBag
@onready var money_label = $HUD/MarginContainer/HBoxContainer/MoneyLabel
@onready var pause_btn = $HUD/MarginContainer/HBoxContainer/PauseButton
@onready var pause_menu = $Pause
@onready var weather_label = $HUD/MarginContainer/HBoxContainer/WeatherLabel
@onready var store = $Store
@onready var store_btn = $HUD/MarginContainer/HBoxContainer/StoreButton

# Sounds References
@onready var sound = $MainSounds

## Tool selection buttons.
@onready var tool_hoe = $Tools/Tool_Hoe
@onready var tool_water = $Tools/Tool_Water
@onready var tool_shovel = $Tools/Tool_Shovel

## Options menu scene.
var OptionsScene := preload("res://scenes/Option.tscn")

## Whether selected a tool for the first time
var first = true

## Cursor icons used when switching tools.
const CURSOR_ICONS = {
	ToolSystem.Tool.HOE: "res://art/tool_hoe.png",
	ToolSystem.Tool.WATER: "res://art/tool_water.png",
	ToolSystem.Tool.SHOVEL: "res://art/tool_shovel.png"
}

## Prepares UI, connects signals, and sets initial tool/weather.
func _ready() -> void:
	# play background audio
	sound.BackgroundNoise()
	# $BackgroundNoise.play()
	
	
	seed_bag.hide()
	
	# Initialize money display
	update_money(MoneyManager.current())
	MoneyManager.money_changed.connect(update_money)

	# Tool button signals
	tool_hoe.pressed.connect(func(): tool_system.select_tool(ToolSystem.Tool.HOE))
	tool_water.pressed.connect(func(): tool_system.select_tool(ToolSystem.Tool.WATER))
	tool_shovel.pressed.connect(func(): tool_system.select_tool(ToolSystem.Tool.SHOVEL))

	# Seed buttons
	seed_bag.seed_selected.connect(func(seed_name: String):
		tool_system.select_seed(seed_name)
	)
	
	# React to tool changes to update UI
	tool_system.tool_changed.connect(_on_tool_changed)
	
	# Default tool
	tool_system.select_tool(ToolSystem.Tool.SHOVEL)
	
	# Pause button
	if pause_btn.pressed:
			if first:
				sound.mOpenSound()
				# $MenuOpen.play()
	pause_btn.pressed.connect(_toggle_pause)
	pause_menu.resume_requested.connect(_resume_game)
	pause_menu.options_requested.connect(_open_options_from_pause)
	
	# Store
	store.hide()
	store_btn.pressed.connect(show_store)
	
	# Seed counts
	SeedInventory.seeds_changed.connect(func(): seed_bag.refresh_counts())
	WeatherManager.weather_changed.connect(func(id: String):
		weather_label.text = "Weather: %s" % id
		weather_label.tooltip_text = WeatherRule.get_brief_description(id)
	)
	# Weather updates
	WeatherManager.force_weather("SUNNY")
	weather_label.tooltip_text = WeatherRule.get_brief_description("SUNNY")

## Opens the store menu.
func show_store() -> void:
	store.open()

## When changes the active tool, updates cursor + UI highlights.
## @param tool Tool enum value.
func _on_tool_changed(t: ToolSystem.Tool) -> void:
	# Play switching SFX (ignore first time)
	if first:
		first = false
	else:
		# $Switchingtool.play()
	# Reset highlights
	for btn in [tool_hoe, tool_water, tool_shovel]:
		btn.modulate = Color.WHITE
	# Highlight selected tool button
	match t:
		ToolSystem.Tool.HOE:
			tool_hoe.modulate = Color.YELLOW
		ToolSystem.Tool.WATER:
			tool_water.modulate = Color.YELLOW
		ToolSystem.Tool.SHOVEL:
			tool_shovel.modulate = Color.YELLOW
		_:
			pass
	# Update cursor icon
	var cursor_path = CURSOR_ICONS.get(t, "")
	if cursor_path != "" and ResourceLoader.exists(cursor_path):
		Input.set_custom_mouse_cursor(
			load(cursor_path),
			Input.CURSOR_ARROW,
			Vector2(16, 16)
		)
	# Seed bag only visible when SHOVEL is active
	if t == ToolSystem.Tool.SHOVEL:
		seed_bag.show()
	else:
		seed_bag.hide()

## Toggles pause menu visibility.
func _toggle_pause() -> void:
	if get_tree().paused:
		_resume_game()
	else:
		_pause_game()

## Pauses the game and opens the pause menu.
func _pause_game() -> void:
	get_tree().paused = true
	$MenuOpen.play()
	pause_menu.open()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE) 

## Resumes the game from pause menu.
func _resume_game() -> void:
	pause_menu.close()
	get_tree().paused = false
	$MenuClose.play()


## Opens the options menu from pause menu.
func _open_options_from_pause() -> void:
	pause_menu.hide()
	$MenuOpen.play()
	var opt: OptionsMenu = OptionsScene.instantiate()
	opt.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	add_child(opt)   
	opt.z_index = 999             
	opt.closed.connect(func(_applied: bool):
		$MenuClose.play()
		opt.queue_free()
		pause_menu.open()
	)
	
	
## Updates the UI money label.
func update_money(current: int) -> void:
	if money_label:
		money_label.text = "$ %d" % current
		

## Handles mouse click, mouse movement, hotkeys, and mouse wheel switching.
func _unhandled_input(event: InputEvent) -> void:
	var current_tool := tool_system.get_selected_tool()
	# Mouse click for tools/seeds
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if current_tool == ToolSystem.Tool.NONE:
			return
		tool_system.handle_click(get_viewport().get_mouse_position())
		
	# Mouse move → highlight tile
	if event is InputEventMouseMotion:
		if current_tool == ToolSystem.Tool.NONE:
			return
		field_root.handle_mouse_movement(
			get_viewport().get_mouse_position()
		)
		
	# Hotkeys for tools (1,2,3)
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1: tool_system.select_tool(ToolSystem.Tool.HOE)
			KEY_2: tool_system.select_tool(ToolSystem.Tool.WATER)
			KEY_3: tool_system.select_tool(ToolSystem.Tool.SHOVEL)
			
	# Mouse wheel tool cycling
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			tool_system.select_next_tool()
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			tool_system.select_previous_tool()
