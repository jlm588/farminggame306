extends Node2D

enum Soil  { GRASS, DRY, WET }
enum Tool  { NONE, HOE, WATER, SHOVEL }

@export var overcast_evap_period: int = 2  
@export var overcast_growth_slow_pct: float = 0.10 

@export var windy_seed_mult: float = 1.5    

@export var heatwave_evap_mult: int = 2   
@export var heatwave_price_mult: float = 1.2     


@onready var ground_map: TileMap = $GroundMap
@onready var plant_map: TileMap = $PlantMap


@export var GROUND_SOURCE_ID: int = 0
const ATLAS_GRASS := Vector2i(0, 0)
const ATLAS_DRY := Vector2i(1, 0)
const ATLAS_WET:= Vector2i(2, 0)

@export var CROP_SOURCE_ID: int = 1
@export var plant_inv: Array[PlanteInv] = []

const GRID_SIZE := 10
var cells: Dictionary[Vector2i, CellData] = {}

@export var water_add: int = 10
const TICK_INTERVAL := 1.0
var tick_accum := 0.0
var _tick_counter: int = 0

@export var rain_water_add: int = 2

signal money_changed(current: int)
var money: int = 0

# The coordinates for the highlighted rectangle. -1 means empty
var rectPosX: float = -1
var rectPosY: float = -1


func _ready() -> void:
	# Set a z_index lower than the highlighted rectangle
	z_index = 0
	init_field()
	# init seed amount
	var names: Array[String] = []
	for p in plant_inv:
		names.append(p.plant_name) 
	SeedInventory.ensure_initialized(names, 5)
	WeatherManager.weather_changed.connect(_on_weather_changed)

func _process(delta: float) -> void:
	if get_tree().paused:
		return 
	tick_accum += delta
	if tick_accum >= TICK_INTERVAL:
		tick_accum = 0.0
		tick_update()

func init_field() -> void:
	cells.clear()
	ground_map.clear()
	plant_map.clear()
	for y in GRID_SIZE:
		for x in GRID_SIZE:
			var pos := Vector2i(x, y)
			var c := CellData.new()
			c.soil = Soil.GRASS
			c.saturation = 0
			c.saturation_max = 5
			c.has_seed = false
			c.seed_type = ""
			c.stage_idx = -1
			c.stage_ticks = 0
			c.ripe_value = 0
			cells[pos] = c
			draw_ground(pos, Soil.GRASS)
			draw_plant(pos, -1)

func tick_update() -> void:
	_tick_counter += 1

	var current_weather := WeatherManager.current()
	var raining   := current_weather == "RAIN"
	var overcast  := current_weather == "OVERCAST"
	var windy     := current_weather == "WINDY"    
	var heatwave  := current_weather == "HEATWAVE"

	# check overcast
	var overcast_evap_this_tick := true
	if overcast:
		overcast_evap_this_tick = (_tick_counter % max(1, overcast_evap_period) == 0)

	for pos in cells.keys():
		var c: CellData = cells[pos]
		if raining:
			_water_cell(pos, c, rain_water_add)
		if c.soil == Soil.WET:
			var do_evaporate := true
			if overcast and not overcast_evap_this_tick:
				do_evaporate = false  
			if do_evaporate:
				var evap_amount := 1
				if heatwave:
					evap_amount = max(1, heatwave_evap_mult)
				if c.saturation > 0:
					c.saturation = max(0, c.saturation - evap_amount)
				if c.saturation <= 0:
					c.saturation = 0
					c.soil = Soil.DRY
					draw_ground(pos, Soil.DRY)
		if c.has_seed and c.stage_idx >= 0:
			var p := get_plant_by_name(c.seed_type)
			if p:
				var last_idx := p.atlas_per_stage.size() - 1
				if c.soil == Soil.WET and c.stage_idx < last_idx:
					c.stage_ticks += 1
					var need := p.ticks_per_stage[c.stage_idx]
					if overcast:
						need = int(ceil(float(need) * (1.0 + max(0.0, overcast_growth_slow_pct))))
					if c.stage_ticks >= need:
						$Plantgrown.play()
						c.stage_idx += 1
						c.stage_ticks = 0
						draw_plant(pos, c.stage_idx)
		cells[pos] = c

		

func get_plant_by_name(plant_name: String) -> PlanteInv:
	for p in plant_inv:
		if p.plant_name == plant_name:
			return p
	return null
	
func draw_ground(pos: Vector2i, soil: int) -> void:
	var atlas := ATLAS_GRASS
	if soil == Soil.DRY:
		atlas = ATLAS_DRY
	elif soil == Soil.WET:
		atlas = ATLAS_WET
	ground_map.set_cell(0, pos, GROUND_SOURCE_ID, atlas)
	
	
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


# Record the highlighted rectangle position based on mouse movment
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


func handle_click(screen_pos: Vector2, tool: int, seed_type: String) -> void:
	if get_tree().paused:
		return
	var local := ground_map.to_local(screen_pos)
	var cell_pos  := ground_map.local_to_map(local)
	if not in_bounds(cell_pos):
		return
	var cell: CellData = cells[cell_pos]
	match tool:
		Tool.HOE:
			apply_hoe(cell_pos, cell)
		Tool.WATER:
			apply_water(cell_pos, cell)
		Tool.SHOVEL:
			apply_shovel(cell_pos, cell, seed_type)
		Tool.NONE:
			pass
	cells[cell_pos] = cell  


func apply_hoe(pos: Vector2i, cell: CellData) -> void:
	if cell.soil == Soil.GRASS:
		cell.soil = Soil.DRY
		cell.saturation = 0
		draw_ground(pos, Soil.DRY)
		# audio
		$Ploptile.play()
		return
	if cell.has_seed:
		var p := get_plant_by_name(cell.seed_type)
		if p and cell.stage_idx == p.atlas_per_stage.size() - 1:
			harvest(pos, cell)


func apply_water(pos: Vector2i, cell: CellData) -> void:
	_water_cell(pos, cell, water_add)
	$Plantwater.play()


func apply_shovel(pos: Vector2i, cell: CellData, seed_type: String) -> void:
	if seed_type == "":
		return
	if cell.has_seed:
		return
	if not (cell.soil == Soil.DRY or cell.soil == Soil.WET):
		return
	var p := get_plant_by_name(seed_type)
	if p == null:
		return
	if not SeedInventory.try_consume_for_plant(seed_type):
		return
	cell.has_seed   = true
	cell.seed_type  = seed_type
	cell.stage_idx  = 0
	cell.stage_ticks = 0
	cell.ripe_value = p.harvest_value
	draw_plant(pos, cell.stage_idx)
	# audio
	$Ploptile.play()

func harvest(pos: Vector2i, cell: CellData) -> void:
	var current_weather := WeatherManager.current()
	var windy := current_weather == "WINDY"
	var heatwave := current_weather == "HEATWAVE"
	var value := cell.ripe_value
	if heatwave:
		value = int(round(float(value) * max(0.0, heatwave_price_mult)))

	money += value
	money_changed.emit(money)

	var seed_name := cell.seed_type
	var p := get_plant_by_name(seed_name)
	if p != null:
		var rng := RandomNumberGenerator.new(); rng.randomize()
		var drop := p.seed_drop_chance
		if windy:
			drop = min(1.0, float(drop) * max(0.0, windy_seed_mult))
		if rng.randf() < drop:
			SeedInventory.add(seed_name, 1)
	cell.has_seed = false
	cell.seed_type = ""
	cell.stage_idx = -1
	cell.stage_ticks = 0
	cell.ripe_value = 0
	draw_plant(pos, -1)
	$Harvest.play()


func in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < GRID_SIZE and p.y < GRID_SIZE


func _on_weather_changed(new_weather: String) -> void:
	if new_weather == "SUNNY":
		for pos in cells.keys():
			var c: CellData = cells[pos]
			if c.soil == Soil.DRY:
				c.soil = Soil.WET
				c.saturation = min(c.saturation_max, max(c.saturation, 1))
				draw_ground(pos, Soil.WET)
			cells[pos] = c

func try_spend_money(amount: int) -> bool:
	if amount <= 0:
		return true
	if money >= amount:
		money -= amount
		money_changed.emit(money)
		return true
	return false

func _water_cell(pos: Vector2i, cell: CellData, amount: int) -> void:
	if cell.soil == CellData.Soil.GRASS:
		return
	if cell.soil == CellData.Soil.DRY or cell.soil == CellData.Soil.WET:
		var before_soil := cell.soil
		cell.saturation = min(cell.saturation + amount, cell.saturation_max)
		if cell.saturation > 0:
			cell.soil = CellData.Soil.WET
		if cell.soil != before_soil:
			draw_ground(pos, cell.soil)
