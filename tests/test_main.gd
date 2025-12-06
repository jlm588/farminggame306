extends GutTest

## The variable to hold the Main instance
var main: Main

## Instantiate Main for each test so Main is fresh
func before_each():
	var scene = preload("res://scenes/main.tscn")
	main = scene.instantiate()
	get_tree().root.add_child(main)

func test_check_initial_states():
	assert_eq(main.first, false)
	
	 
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
