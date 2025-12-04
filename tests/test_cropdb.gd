extends GutTest

## The variable to hold the Main instance
var main: Main

func before_each():
	var scene = preload("res://scenes/main.tscn")
	main = scene.instantiate()
	get_tree().root.add_child(main)
	

func test_get_by_name():
	assert_eq(CropDb.get_by_name("Corn").plant_name, "Corn")
	assert_eq(CropDb.get_by_name("Pear").plant_name, "Pear")
	assert_eq(CropDb.get_by_name("Grape").plant_name, "Grape")
	assert_eq(CropDb.get_by_name("Lemon").plant_name, "Lemon")
	assert_eq(CropDb.get_by_name("Potato").plant_name, "Potato")
	assert_eq(CropDb.get_by_name("Radish").plant_name, "Radish")
	assert_eq(CropDb.get_by_name("Tomato").plant_name, "Tomato")
	assert_eq(CropDb.get_by_name("Cucumber").plant_name, "Cucumber")
	assert_eq(CropDb.get_by_name("Eggplant").plant_name, "Eggplant")
