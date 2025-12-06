class_name FieldRoot
extends Node2D

## FieldRoot: Core controller for all tile logic in the farm grid.
##
## This node manages:
## - A 2D grid of [CellData] instances (soil, moisture, crop states)
## - Rendering soil and plants on two TileMaps ([member ground_map], [member plant_map])
## - Weather-driven simulation per tick (watering, evaporation, growth)
## - Player interactions such as hoeing, watering, planting, and harvesting

## Player tool actions
enum Tool  { NONE, HOE, WATER, SHOVEL }

## TileMap used for rendering soil.
@onready var ground_map: TileMap = $GroundMap
## TileMap used for rendering crops by growth stage.
@onready var plant_map: TileMap = $PlantMap
## TileSet source ID for soil tiles.
@export var GROUND_SOURCE_ID: int = 0
@onready var sounds: = $"../Sounds"

## Atlas coordinates for different soil types.
const ATLAS_GRASS := Vector2i(0, 0)
const ATLAS_DRY := Vector2i(1, 0)
const ATLAS_WET:= Vector2i(2, 0)

## TileSet source ID for crop tiles.
@export var CROP_SOURCE_ID: int = 1

## Logical grid dimensions (10×10).
const GRID_SIZE := 10

## Dictionary mapping cell coordinates → [CellData]
var cells: Dictionary[Vector2i, CellData] = {}

## Amount of water added when the WATER tool is used.
@export var water_add: int = 10

## Seconds between simulation ticks.
const TICK_INTERVAL := 1.0

## Accumulator used for timing tick updates.
var tick_accum := 0.0

## Counts total ticks since game start
var _tick_counter: int = 0



## Current highlight rectangle position used by the UI.
## -1 means no valid tile is highlighted.
var rectPosX: float = -1
var rectPosY: float = -1

## Initializes the grid and seed inventory on startup.
## Creates a fresh 10×10 map of [CellData] and renders initial soil.
func _ready() -> void:
	z_index = 0
	init_field()
	# init seed amount
	var names: Array[String] = []
	for p in CropDb.plant_inv:
		names.append(p.plant_name)
	SeedInventory.ensure_initialized(names, 5)

## Advances the simulation timer and triggers [method tick_update].
## @param delta Time since last frame.
## @return void
func _process(delta: float) -> void:
	if get_tree().paused:
		return 
	tick_accum += delta
	if tick_accum >= TICK_INTERVAL:
		tick_accum = 0.0
		tick_update()

## Clears and reinitializes all tiles in the grid.
## Creates a fresh [CellData] for each position and renders soil/empty plant.
## @return void
func init_field() -> void:
	cells.clear()
	ground_map.clear()
	plant_map.clear()
	for y in GRID_SIZE:
		for x in GRID_SIZE:
			var pos := Vector2i(x, y)
			var c := CellData.new()
			c.reset()
			cells[pos] = c
			draw_ground(pos, CellData.Soil.GRASS)
			draw_plant(pos, -1)

## Executes one simulation tick:
## - Applies weather-based automatic watering
## - Applies evaporation rules
## - Advances plant growth stages
## All numeric effects come from [WeatherRules.get_mods].
## @return void
func tick_update() -> void:
	_tick_counter += 1
	# Read all weather-dependent modifiers from WeatherRules
	var mods := WeatherRule.get_mods()
	var evap_every :float = max(1, float(mods.evap_every_n_ticks))
	var auto_water := int(mods.auto_water_add)
	var evap_amount :float = max(1, float(mods.evap_amount))
	var growth_need_mult :float = max(0.0001, float(mods.growth_need_mult))
	for pos in cells.keys():
		var c: CellData = cells[pos]
		# Auto water (RAIN)
		if auto_water > 0:
			_water_cell(pos, c, auto_water)
		# Evaporation: only on certain ticks, and only for WET soil
		if c.soil == CellData.Soil.WET:
			var evap_every_i := int(evap_every)
			var do_evap := (_tick_counter % evap_every_i == 0)
			if do_evap:
				var soil_changed := c.evaporate(evap_amount)
				if soil_changed:
					draw_ground(pos, c.soil)
		# Growth: when tile has a seed, is WET, and not at last stage
		if c.has_seed and c.soil == CellData.Soil.WET:
			var p := get_plant_by_name(c.seed_type)
			if p:
				var last_idx := p.atlas_per_stage.size() - 1

				if c.stage_idx < last_idx:
					var base_need := p.ticks_per_stage[c.stage_idx]
					var need := int(ceil(float(base_need) * growth_need_mult))

					if c.advance_growth(p, need):
						sounds.plantgrownSound()
						# $Plantgrown.play()
						draw_plant(pos, c.stage_idx)
		cells[pos] = c

## Retrieves crop definition from the global [CropDB].
## @param plant_name Name of crop.
## @return PlanteInv or null.
func get_plant_by_name(plant_name: String) -> PlanteInv:
	return CropDb.get_by_name(plant_name)

## Updates the soil TileMap for a given cell.
## @param pos Grid coordinate.
## @param soil Soil type constant.
func draw_ground(pos: Vector2i, soil: int) -> void:
	var atlas := ATLAS_GRASS
	if soil == CellData.Soil.DRY:
		atlas = ATLAS_DRY
	elif soil == CellData.Soil.WET:
		atlas = ATLAS_WET
	ground_map.set_cell(0, pos, GROUND_SOURCE_ID, atlas)
	
## Renders crop at its current growth stage; or clears cell if stage < 0.
## @param pos Grid coordinate.
## @param stage_idx Growth stage to render (-1 clears).
func draw_plant(pos: Vector2i, stage_idx: int) -> void:
	if stage_idx < 0:
		plant_map.erase_cell(0, pos)
		return
	var c := cells[pos]
	var p := get_plant_by_name(c.seed_type)
	if p == null:
		plant_map.erase_cell(0, pos)
		return
	var atlas := p.atlas_per_stage[stage_idx]
	plant_map.set_cell(0, pos, CROP_SOURCE_ID, atlas)


## Updates rectangle highlight based on mouse movement.
## @param screen_pos Mouse position in screen space.
func handle_mouse_movement(screen_pos: Vector2):
	if get_tree().paused:
		return
	var local := ground_map.to_local(screen_pos)
	var cell_pos  := ground_map.local_to_map(local)
	if not in_bounds(cell_pos):
		rectPosX = -1
		rectPosY = -1
		return
	var local_pos := ground_map.map_to_local(cell_pos)
	rectPosX = local_pos.x - 15 
	rectPosY = local_pos.y - 15

## Returns true if coordinate is inside the grid.
func in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < GRID_SIZE and p.y < GRID_SIZE

## Internal helper to apply watering, updating rendering if soil state changes.
func _water_cell(pos: Vector2i, cell: CellData, amount: int) -> void:
	var soil_changed := cell.water(amount)
	if soil_changed:
		draw_ground(pos, cell.soil)
