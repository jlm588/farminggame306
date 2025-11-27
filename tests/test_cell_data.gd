extends "res://addons/gut/test.gd"

var cell: CellData
var plant_def: PlanteInv

func before_each():
	cell = CellData.new()
	cell.reset()

	plant_def = PlanteInv.new()
	plant_def.plant_name = "TestPlant"
	plant_def.atlas_per_stage = [Vector2i.ZERO, Vector2i.ONE]
	plant_def.ticks_per_stage = [2, 999]
	plant_def.harvest_value = 10

func test_reset_sets_default_values():
	cell.soil = CellData.Soil.WET
	cell.saturation = 5
	cell.has_seed = true
	cell.seed_type = "Tomato"
	cell.stage_idx = 2
	cell.stage_ticks = 3
	cell.ripe_value = 99

	cell.reset()

	assert_eq(cell.soil, CellData.Soil.GRASS, "Soil should be GRASS after reset")
	assert_eq(cell.saturation, 0)
	assert_false(cell.has_seed)
	assert_eq(cell.seed_type, "")
	assert_eq(cell.stage_idx, -1)
	assert_eq(cell.stage_ticks, 0)
	assert_eq(cell.ripe_value, 0)

func test_water_on_grass_does_nothing():
	cell.soil = CellData.Soil.GRASS
	cell.saturation = 0

	var changed := cell.water(5)

	assert_false(changed)
	assert_eq(cell.soil, CellData.Soil.GRASS)
	assert_eq(cell.saturation, 0)

func test_water_on_dry_makes_wet():
	cell.soil = CellData.Soil.DRY
	cell.saturation = 0
	cell.saturation_max = 10

	var changed := cell.water(3)

	assert_true(changed, "Soil should change from DRY to WET")
	assert_eq(cell.soil, CellData.Soil.WET)
	assert_eq(cell.saturation, 3)

func test_evaporate_to_dry():
	cell.soil = CellData.Soil.WET
	cell.saturation = 2

	var changed := cell.evaporate(5)

	assert_true(changed, "Soil should become DRY")
	assert_eq(cell.soil, CellData.Soil.DRY)
	assert_eq(cell.saturation, 0)

func test_can_plant_only_on_dry_or_wet_without_seed():
	cell.reset()
	cell.soil = CellData.Soil.DRY
	assert_true(cell.can_plant())

	cell.soil = CellData.Soil.WET
	cell.has_seed = false
	assert_true(cell.can_plant())

	cell.soil = CellData.Soil.GRASS
	assert_false(cell.can_plant())

	cell.soil = CellData.Soil.DRY
	cell.has_seed = true
	assert_false(cell.can_plant())

func test_plant_and_clear_after_harvest():
	cell.plant("Tomato", 15)

	assert_true(cell.has_seed)
	assert_eq(cell.seed_type, "Tomato")
	assert_eq(cell.stage_idx, 0)
	assert_eq(cell.ripe_value, 15)

	cell.clear_after_harvest()

	assert_false(cell.has_seed)
	assert_eq(cell.seed_type, "")
	assert_eq(cell.stage_idx, -1)
	assert_eq(cell.ripe_value, 0)

func test_advance_growth_requires_enough_ticks():
	cell.soil = CellData.Soil.WET
	cell.plant("TestPlant", 10)

	var changed1 := cell.advance_growth(plant_def, 2)
	assert_false(changed1, "Not enough ticks yet")
	assert_eq(cell.stage_idx, 0)
	assert_eq(cell.stage_ticks, 1)

	var changed2 := cell.advance_growth(plant_def, 2)
	assert_true(changed2, "Stage should advance after required ticks")
	assert_eq(cell.stage_idx, 1)
	assert_eq(cell.stage_ticks, 0)

	# Last stage, further calls do nothing.
	var changed3 := cell.advance_growth(plant_def, 2)
	assert_false(changed3)
	assert_eq(cell.stage_idx, 1)
