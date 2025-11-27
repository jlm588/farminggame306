extends "res://addons/gut/test.gd"

var store: Store


func before_each():
	
	CropDb.plant_inv.clear()
	SeedInventory._counts.clear()
	MoneyManager.set_amount(0)
	
	var p := PlanteInv.new()
	p.plant_name = "Tomato"
	p.seed_cost = 5
	p.harvest_value = 10
	CropDb.plant_inv.append(p)
	
	SeedInventory.ensure_initialized(["Tomato"], 0)
	
	var scene := preload("res://scenes/store.tscn") 
	store = scene.instantiate()
	add_child(store)
	store.open()


func test_refresh_builds_list_and_shows_money():
	MoneyManager.set_amount(100)
	SeedInventory.add("Tomato", 2)
	store._refresh()
	
	assert_eq(store.list.get_item_count(), 1, "Store should list one crop")
	
	var text := store.list.get_item_text(0)
	assert_true(text.find("Tomato") != -1, "List item should contain plant name")
	assert_true(text.find("Quantity: 2") != -1, "List item should show current quantity")
	assert_true(text.find("Price: 5") != -1, "List item should show price")

	assert_eq(store.money_lbl.text, "Money: $100")


func test_buy_selected_success_reduces_money_and_adds_seeds():
	MoneyManager.set_amount(20)
	SeedInventory.ensure_initialized(["Tomato"], 0)
	store._refresh()
	
	store.list.select(0)
	
	store._buy_selected(3)
	
	assert_eq(MoneyManager.current(), 5, "Money should decrease by total price")
	assert_eq(SeedInventory.get_count("Tomato"), 3, "Seeds should be added on successful purchase")


func test_buy_selected_fails_when_not_enough_money():
	MoneyManager.set_amount(10)
	SeedInventory.ensure_initialized(["Tomato"], 0)
	store._refresh()
	
	store.list.select(0)
	
	store._buy_selected(3)
	assert_eq(MoneyManager.current(), 10, "Money should not change if purchase fails")
	assert_eq(SeedInventory.get_count("Tomato"), 0, "Seed count should not change if purchase fails")


func test_buy_selected_does_nothing_when_nothing_selected():
	MoneyManager.set_amount(50)
	SeedInventory.ensure_initialized(["Tomato"], 0)
	store._refresh()
	
	store._buy_selected(1)
	assert_eq(MoneyManager.current(), 50, "Money should not change if no item is selected")
	assert_eq(SeedInventory.get_count("Tomato"), 0)
