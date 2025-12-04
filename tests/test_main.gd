extends GutTest

## The variable to hold the Main instance
var main: Main

## Instantiate Main for each test so Main is fresh
func before_each():
	var scene = preload("res://scenes/main.tscn")
	main = scene.instantiate()
	get_tree().root.add_child(main)

func test_check_initial_states():
	# The variable first should be false after _ready()
	assert_eq(main.first, false)
	# The selected seed type should be empty at first
	assert_eq(main.selected_seed_type, "")

func test_select_tool():
	# Initially, the selected tool should be shovel
	assert_eq(main.selected_tool, main.Tool.SHOVEL)
	assert_eq(main.tool_hoe.modulate, Color.WHITE)
	assert_eq(main.tool_water.modulate, Color.WHITE)
	assert_eq(main.tool_shovel.modulate, Color.YELLOW)
	
	# Try selecting hoe
	main.select_tool(main.Tool.HOE)
	assert_eq(main.selected_tool, main.Tool.HOE)
	assert_eq(main.tool_hoe.modulate, Color.YELLOW)
	assert_eq(main.tool_water.modulate, Color.WHITE)
	assert_eq(main.tool_shovel.modulate, Color.WHITE)
	
	# Try selecting water
	main.select_tool(main.Tool.WATER)
	assert_eq(main.selected_tool, main.Tool.WATER)
	assert_eq(main.tool_hoe.modulate, Color.WHITE)
	assert_eq(main.tool_water.modulate, Color.YELLOW)
	assert_eq(main.tool_shovel.modulate, Color.WHITE)
	
	# Try selecting shovel
	main.select_tool(main.Tool.SHOVEL)
	assert_eq(main.selected_tool, main.Tool.SHOVEL)
	assert_eq(main.tool_hoe.modulate, Color.WHITE)
	assert_eq(main.tool_water.modulate, Color.WHITE)
	assert_eq(main.tool_shovel.modulate, Color.YELLOW)
	
	# Try selecting none
	main.select_tool(main.Tool.NONE)
	assert_eq(main.selected_tool, main.Tool.NONE)
	assert_eq(main.tool_hoe.modulate, Color.WHITE)
	assert_eq(main.tool_water.modulate, Color.WHITE)
	assert_eq(main.tool_shovel.modulate, Color.WHITE)
	 
func test_show_store():
	main.show_store()
	assert_eq(main.store.visible, true)

func test_toggle_pause():
	# Expect paused to be true after triggering pause
	main._toggle_pause()
	assert_eq(get_tree().paused, true)
	
	# Expect reversal after the second pause triggering
	main._toggle_pause()
	assert_eq(get_tree().paused, false)
	
func test_pause_game():
	main._pause_game()
	assert_eq(get_tree().paused, true)
	
func test_resume_game():
	main._resume_game()
	assert_eq(get_tree().paused, false)
	
	main._pause_game()
	assert_eq(get_tree().paused, true)
	
	main._resume_game()
	assert_eq(get_tree().paused, false)

func test_update_money():
	main.update_money(1)
	assert_eq(main.money_label.text, "$ 1")
	
	main.update_money(100)
	assert_eq(main.money_label.text, "$ 100")
	
	main.update_money(2025)
	assert_eq(main.money_label.text, "$ 2025")

func test_select_next_tool():
	main.select_next_tool()
	assert_eq(main.selected_tool, main.Tool.HOE)
	
	main.select_next_tool()
	assert_eq(main.selected_tool, main.Tool.WATER)
	
	main.select_next_tool()
	assert_eq(main.selected_tool, main.Tool.SHOVEL)

func test_select_previous_tool():
	main.select_previous_tool()
	assert_eq(main.selected_tool, main.Tool.WATER)
	
	main.select_previous_tool()
	assert_eq(main.selected_tool, main.Tool.HOE)
	
	main.select_previous_tool()
	assert_eq(main.selected_tool, main.Tool.SHOVEL)
