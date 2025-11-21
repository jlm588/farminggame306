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

## Tools available to the player UI.
enum Tool { NONE, HOE, WATER, SHOVEL }

## References to UI subnodes and gameplay controller.
@onready var field_root = $FieldRoot
@onready var seed_bag: SeedBag = $SeedBag
@onready var money_label = $HUD/MarginContainer/HBoxContainer/MoneyLabel
@onready var pause_btn = $HUD/MarginContainer/HBoxContainer/PauseButton
@onready var pause_menu = $Pause
@onready var weather_label = $HUD/MarginContainer/HBoxContainer/WeatherLabel
@onready var store = $Store
@onready var store_btn = $HUD/MarginContainer/HBoxContainer/StoreButton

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
	Tool.HOE: "res://art/tool_hoe.png",
	Tool.WATER: "res://art/tool_water.png",
	Tool.SHOVEL: "res://art/tool_shovel.png"
}

## Currently selected tool.
var selected_tool: Tool = Tool.NONE     
## Currently selected seed type (only used for shovel).
var selected_seed_type: String = ""

## Prepares UI, connects signals, and sets initial tool/weather.
func _ready() -> void:
	# play background audio
	$BackgroundNoise.play()
	
	seed_bag.hide()
	selected_seed_type = ""
	
	# Initialize money display
	update_money(MoneyManager.current())
	MoneyManager.money_changed.connect(update_money)

	# Tool button signals
	tool_hoe.pressed.connect(func(): select_tool(Tool.HOE))
	tool_water.pressed.connect(func(): select_tool(Tool.WATER))
	tool_shovel.pressed.connect(func(): select_tool(Tool.SHOVEL))

	# Seed buttons
	seed_bag.seed_selected.connect(func(seed_name: String): selected_seed_type = seed_name)

	# Start with default tool
	select_tool(Tool.SHOVEL)
	
	# Pause button
	if pause_btn.pressed:
			if first:
				$MenuOpen.play()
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
	)
	# Weather updates
	WeatherManager.force_weather("SUNNY")

## Opens the store menu.
func show_store() -> void:
	store.open()

## Changes the active tool, updates cursor + UI highlights.
## @param tool Tool enum value.
func select_tool(tool: Tool) -> void:
	#Audio played
	if first:
		first = false
	else:
		$Switchingtool.play()
	selected_tool = tool

	# Reset highlights and scale
	for btn in [tool_hoe, tool_water, tool_shovel]:
		btn.modulate = Color.WHITE

	# Highlight selected tool
	match tool:
		Tool.HOE:
			tool_hoe.modulate = Color.YELLOW
		Tool.WATER:
			tool_water.modulate = Color.YELLOW
		Tool.SHOVEL:
			tool_shovel.modulate = Color.YELLOW

	# Update cursor
	var cursor_path = CURSOR_ICONS.get(tool, "")
	if cursor_path != "" and ResourceLoader.exists(cursor_path):
		# Offset so cursor is centered
		Input.set_custom_mouse_cursor(load(cursor_path), Input.CURSOR_ARROW, Vector2(16, 16))

	# Seed bag visible only for shovel
	if tool == Tool.SHOVEL:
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
	# Mouse click for tools/seeds
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if selected_tool == Tool.NONE:
			return
		field_root.call("handle_click",
			get_viewport().get_mouse_position(),
			selected_tool,
			selected_seed_type
		)
		
	# Call the highlighted rectangle funciton if mouse moves
	if event is InputEventMouseMotion:
		if selected_tool == Tool.NONE:
			return
		field_root.call("handle_mouse_movement",
			get_viewport().get_mouse_position(),
		)
		
	# Hotkeys for tools (1,2,3)
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1: select_tool(Tool.HOE)
			KEY_2: select_tool(Tool.WATER)
			KEY_3: select_tool(Tool.SHOVEL)
			
	# Add inside _unhandled_input
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			select_next_tool()
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			select_previous_tool()

## Cycles forward through available tools.
func select_next_tool() -> void:
	#audio play
	$Switchingtool.play()
	var tool_order = [Tool.HOE, Tool.WATER, Tool.SHOVEL]
	var index = tool_order.find(selected_tool)
	var next_index = (index + 1) % tool_order.size()
	select_tool(tool_order[next_index])

## Cycles backward through available tools.
func select_previous_tool() -> void:
	#audio play
	$Switchingtool.play()
	var tool_order = [Tool.HOE, Tool.WATER, Tool.SHOVEL]
	var index = tool_order.find(selected_tool)
	var prev_index = (index - 1 + tool_order.size()) % tool_order.size()
	select_tool(tool_order[prev_index])
