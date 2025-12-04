extends GutTest

## The variable to hold the Seed Inventory instance
var seed_inventory: Seed_Inventory

## Instantiate Main for each test so Main is fresh
func before_each():
	seed_inventory = Seed_Inventory.new()
	var names: Array[String] = []
	for p in CropDb.plant_inv:
		names.append(p.plant_name)
	seed_inventory.ensure_initialized(names, 5)

func test_get_count():
	assert_eq(seed_inventory.get_count("Corn"), 5)
	assert_eq(seed_inventory.get_count("Pear"), 5)
	assert_eq(seed_inventory.get_count("Grape"), 5)
	assert_eq(seed_inventory.get_count("Lemon"), 5)
	assert_eq(seed_inventory.get_count("Potato"), 5)
	assert_eq(seed_inventory.get_count("Radish"), 5)
	assert_eq(seed_inventory.get_count("Tomato"), 5)
	assert_eq(seed_inventory.get_count("Cucumber"), 5)
	assert_eq(seed_inventory.get_count("Eggplant"), 5)

func test_try_consume_for_plant():
	assert_eq(seed_inventory.try_consume_for_plant("Corn"), true)
	assert_eq(seed_inventory.try_consume_for_plant("Corn"), true)
	assert_eq(seed_inventory.try_consume_for_plant("Corn"), true)
	assert_eq(seed_inventory.try_consume_for_plant("Corn"), true)
	assert_eq(seed_inventory.try_consume_for_plant("Corn"), true)
	assert_eq(seed_inventory.try_consume_for_plant("Corn"), false)
	
func test_add():
	seed_inventory.add("Zombie", 100)
	assert_eq(seed_inventory.get_count("Zombie"), 100)
