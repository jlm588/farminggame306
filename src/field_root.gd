
extends Node2D

const GRID_SIZE := 10
const WET_DURATION := 10.0
const GROW_STEP := 5.0
const TILE_PX := 32 
const PADDING := 2
const GROUND_COLORS: Array[Color] = [
	Color(0.50, 0.80, 0.50, 1.0), # GRASS
	Color(0.70, 0.50, 0.40, 1.0), # DRY
	Color(0.30, 0.20, 0.20, 1.0)  # WET
]
const GRID_COLOR := Color(0, 0, 0, 1)


enum Soil  { GRASS, DRY, WET }
enum Stage { NONE, SEED, GROW, PLANT }
enum Tool { NONE, HOE, WATER, SHOVEL }


@onready var tilemap: TileMap      = $FieldMap
@onready var ground:  TileMapLayer = $FieldMap/GroundLayer   
@onready var plants:  TileMapLayer = $FieldMap/PlantLayer    


var GROUND_SOURCE_ID: int
var PLANT_SOURCE_ID: int
var TILE_GRASS_ATLAS: Vector2i
var TILE_DRY_ATLAS:   Vector2i
var TILE_WET_ATLAS:   Vector2i


@export var PLANT_SEED_SOURCE_ID: int = 0
@export var PLANT_SEED_ATLAS: Vector2i = Vector2i(0, 0)
@export var PLANT_GROW_SOURCE_ID: int = 1
@export var PLANT_GROW_ATLAS: Vector2i = Vector2i(0, 0)
@export var PLANT_PLANT_SOURCE_ID: int = 2
@export var PLANT_PLANT_ATLAS: Vector2i = Vector2i(0, 0)
@export var plant_inv: Array[PlanteInv] = [] 


var cells: Dictionary[Vector2i, CellData] = {}

func _ready() -> void:
	make_solid_tileset()   
	build_initial_field()  

func _process(delta: float) -> void:
	for pos: Vector2i in cells.keys():
		var cell: CellData = cells[pos]

		# countdow wet state
		if cell.soil == Soil.WET:
			cell.moist_left = max(0.0, cell.moist_left - delta)
			if cell.moist_left <= 0.0:
				cell.soil = Soil.DRY
				draw_ground(pos, cell.soil)

		# countdow plant growth
		if cell.has_seed and cell.stage != Stage.PLANT and cell.soil == Soil.WET:
			cell.grow_left = max(0.0, cell.grow_left - delta)
			if cell.grow_left <= 0.0:
				growth(pos, cell)

		cells[pos] = cell 


func handle_click(screen_pos: Vector2, tool: int, seed_type: String) -> void:
	var local: Vector2     = tilemap.to_local(screen_pos)
	var cell_pos: Vector2i = tilemap.local_to_map(local)
	if not in_bounds(cell_pos):
		return

	var cell: CellData = cells[cell_pos]
	match tool:
		Tool.HOE: apply_hoe(cell_pos, cell)
		Tool.WATER: apply_water(cell_pos, cell)
		Tool.SHOVEL: apply_shovel(cell_pos, cell, seed_type)
		Tool.NONE:   pass  
	cells[cell_pos] = cell


func build_initial_field() -> void:
	cells.clear()
	ground.clear()
	plants.clear()

	for y in GRID_SIZE:
		for x in GRID_SIZE:
			var pos := Vector2i(x, y)

			var cell := CellData.new()
			cell.soil = Soil.GRASS
			cell.has_seed = false
			cell.stage = Stage.NONE
			cell.moist_left = 0.0
			cell.grow_left = 0.0
			cell.seed_type = ""
			cells[pos] = cell

			draw_ground(pos, Soil.GRASS)
			draw_plant(pos, Stage.NONE)

func draw_ground(pos: Vector2i, soil: int) -> void:
	var atlas := TILE_GRASS_ATLAS
	if soil == Soil.DRY:
		atlas = TILE_DRY_ATLAS
	elif soil == Soil.WET:
		atlas = TILE_WET_ATLAS
	ground.set_cell(pos, GROUND_SOURCE_ID, atlas)
	
func get_plant_by_name(plant_name: String) -> PlanteInv:
	for p in plant_inv:
		if p.plant_name == plant_name:
			return p
	return null


func draw_plant(pos: Vector2i, stage: int) -> void:
	if stage == Stage.NONE:
		plants.erase_cell(pos)
		return
	var cell := cells[pos]
	var plant := get_plant_by_name(cell.seed_type) 
	if plant == null:
		plants.erase_cell(pos)
		return
	var source_id := plant.seed_source_id
	var atlas     := plant.seed_atlas
	match stage:
		Stage.SEED:  source_id = plant.seed_source_id;  atlas = plant.seed_atlas
		Stage.GROW:  source_id = plant.grow_source_id;  atlas = plant.grow_atlas
		Stage.PLANT: source_id = plant.plant_source_id; atlas = plant.plant_atlas

	plants.set_cell(pos, source_id, atlas)



func apply_hoe(pos: Vector2i, cell: CellData) -> void:
	if cell.soil == Soil.GRASS:
		cell.soil = Soil.DRY
		draw_ground(pos, cell.soil)

func apply_water(pos: Vector2i, cell: CellData) -> void:
	if cell.soil == Soil.DRY:
		cell.soil = Soil.WET
		cell.moist_left = WET_DURATION
		draw_ground(pos, cell.soil)
	elif cell.soil == Soil.WET:
		cell.moist_left = WET_DURATION
	else:
		return

func apply_shovel(pos: Vector2i, cell: CellData, seed_type: String) -> void:
	if cell.has_seed:
		return
	if seed_type == "":
		return
	if cell.soil == Soil.DRY or cell.soil == Soil.WET:
		cell.has_seed = true
		cell.seed_type = seed_type
		cell.stage = Stage.SEED
		cell.grow_left = GROW_STEP
		draw_plant(pos, cell.stage)

func growth(pos: Vector2i, cell: CellData) -> void:
	if cell.stage == Stage.SEED:
		cell.stage = Stage.GROW
		cell.grow_left = GROW_STEP
	elif cell.stage == Stage.GROW:
		cell.stage = Stage.PLANT
		cell.grow_left = 0.0
	draw_plant(pos, cell.stage)


func make_solid_tileset() -> void:
	var ts := tilemap.tile_set
	if ts == null:
		ts = TileSet.new()
		tilemap.tile_set = ts
		
	var ground_tex := make_row_texture(GROUND_COLORS, TILE_PX, PADDING, GRID_COLOR)
	var ground_src := TileSetAtlasSource.new()
	
	ground_src.texture = ground_tex
	ground_src.texture_region_size = Vector2i(TILE_PX, TILE_PX)
	
	for i in range(GROUND_COLORS.size()):
		var coord := Vector2i(i, 0)
		if not ground_src.has_tile(coord):
			ground_src.create_tile(coord)

	GROUND_SOURCE_ID = ts.add_source(ground_src)
	TILE_GRASS_ATLAS = Vector2i(0, 0)
	TILE_DRY_ATLAS   = Vector2i(1, 0)
	TILE_WET_ATLAS   = Vector2i(2, 0)
	
	ts.tile_size = Vector2i(TILE_PX, TILE_PX)


func make_row_texture(colors: Array[Color], tile_px: int, padding: int, color: Color) -> Texture2D:
	var w := tile_px * colors.size()
	var h := tile_px
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(color)

	for i in range(colors.size()):
		var c := colors[i]
		var x0 := i * tile_px + padding
		var y0 := padding
		var x1 := (i + 1) * tile_px - padding
		var y1 := tile_px - padding
		for y in range(y0, y1):
			for x in range(x0, x1):
				img.set_pixel(x, y, c)
				
	return ImageTexture.create_from_image(img)

func in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < GRID_SIZE and p.y < GRID_SIZE
