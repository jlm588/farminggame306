extends "res://addons/gut/test.gd"

var bag: SeedBag

func before_each():

	SeedInventory._counts.clear()
	var scene := preload("res://scenes/seedBag.tscn") 
	bag = scene.instantiate()
	add_child(bag)
	
	SeedInventory.ensure_initialized([
		"Eggplant", "Tomato", "Lemon",
		"Corn", "Cucumber", "Grape",
		"Pear", "Potato", "Radish"
	], 0)

	bag.refresh_counts()


func test_refresh_counts_sets_badges_and_disables_buttons():
	SeedInventory.add("Eggplant", 3)
	bag.refresh_counts()

	assert_eq(bag.badge_eggplant.text, "3", "Eggplant badge should show count")
	assert_true(bag.seed_eggplant.disabled == false, "Eggplant button should be enabled")

	assert_eq(bag.badge_tomato.text, "0", "Tomato badge should show 0")
	assert_true(bag.seed_tomato.disabled, "Tomato button should be disabled when count is 0")


func test_seed_selected_emitted_only_when_has_seeds():
	SeedInventory.ensure_initialized(["Eggplant"], 0)
	bag.refresh_counts()
	
	watch_signals(bag)
	bag.seed_eggplant.emit_signal("pressed")
	assert_signal_not_emitted(bag, "seed_selected")
	
	SeedInventory.add("Eggplant", 1)
	bag.refresh_counts()
	
	watch_signals(bag)
	bag.seed_eggplant.emit_signal("pressed")
	assert_signal_emitted(bag, "seed_selected")
	assert_signal_emitted_with_parameters(bag, "seed_selected", ["Eggplant"])
