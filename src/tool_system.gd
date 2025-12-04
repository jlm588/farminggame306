extends Node
class_name ToolSystem

## Tool types used by UI and gameplay.
enum Tool { NONE, HOE, WATER, SHOVEL }

signal tool_changed(new_tool: Tool)
signal seed_changed(new_seed: String)

## Reference to FieldRoot (set in the editor).
@export var field_root_path: NodePath
@onready var field_root: FieldRoot = get_node(field_root_path)

## Currently selected tool.
var _selected_tool: Tool = Tool.NONE

## Currently selected seed type 
var _selected_seed: String = ""
@onready var sfx_ploptile: AudioStreamPlayer   = field_root.get_node("Ploptile")
@onready var sfx_plantwater: AudioStreamPlayer = field_root.get_node("Plantwater")
@onready var sfx_harvest: AudioStreamPlayer    = field_root.get_node("Harvest")
@onready var sfx_plantgrown: AudioStreamPlayer = field_root.get_node("Plantgrown")

## Gets the currently selected tool.
## @return Tool The active tool chosen by the player (HOE, WATER, SHOVEL, or NONE).
func get_selected_tool() -> Tool:
	return _selected_tool

## Gets the currently selected seed type.
## @return String The name of the selected seed, or "" if none.
func get_selected_seed() -> String:
	return _selected_seed

## Selects the active tool used for field interaction.
## @param t Tool The tool to select (HOE, WATER, SHOVEL, or NONE).
## @return void
func select_tool(t: Tool) -> void:
	if _selected_tool == t:
		return
	_selected_tool = t
	tool_changed.emit(_selected_tool)

## Selects which seed will be planted when the SHOVEL tool is active.
## @param seed_name String The plant name to select for planting.
## @return void
func select_seed(seed_name: String) -> void:
	if _selected_seed == seed_name:
		return
	_selected_seed = seed_name
	seed_changed.emit(_selected_seed)

## Cycles forward through available tools.
func select_next_tool() -> void:
	var order = [Tool.HOE, Tool.WATER, Tool.SHOVEL]
	var idx := order.find(_selected_tool)
	if idx == -1:
		select_tool(Tool.SHOVEL)
		return
	select_tool(order[(idx + 1) % order.size()])

## Cycles backward through available tools.
func select_previous_tool() -> void:
	var order = [Tool.HOE, Tool.WATER, Tool.SHOVEL]
	var idx := order.find(_selected_tool)
	if idx == -1:
		select_tool(Tool.SHOVEL)
		return
	select_tool(order[(idx - 1 + order.size()) % order.size()])


## Handles tool actions (hoe, water, plant) on click.
## @param screen_pos Mouse position.
## @param tool Tool enum value.
## @param seed_type Seed type for planting.
func handle_click(screen_pos: Vector2) -> void:
	if get_tree().paused:
		return
		
	var tool := _selected_tool
	if tool == Tool.NONE:
		return
		
	var ground_map: TileMap = field_root.ground_map
	var local := ground_map.to_local(screen_pos)
	var cell_pos := ground_map.local_to_map(local)
	
	if not field_root.in_bounds(cell_pos):
		return
		
	var cells := field_root.cells
	var cell: CellData = cells[cell_pos]
	
	match tool:
		Tool.HOE:
			_apply_hoe(cell_pos, cell)
		Tool.WATER:
			_apply_water(cell_pos, cell)
		Tool.SHOVEL:
			_apply_shovel(cell_pos, cell, _selected_seed)
		Tool.NONE:
			pass
			
	cells[cell_pos] = cell
	field_root.cells = cells


## Applies hoe behavior:
## - GRASS → DRY
## - If crop mature → harvest
func _apply_hoe(pos: Vector2i, cell: CellData) -> void:
	# Turn GRASS into DRY soil
	if cell.soil == CellData.Soil.GRASS:
		cell.soil = CellData.Soil.DRY
		cell.saturation = 0
		field_root.draw_ground(pos, cell.soil)
		if sfx_ploptile:
			sfx_ploptile.play()
		return
	# Harvest if there is a fully grown crop
	if cell.has_seed:
		var p := field_root.get_plant_by_name(cell.seed_type)
		if p and cell.stage_idx == p.atlas_per_stage.size() - 1:
			_harvest(pos, cell)

## Uses watering tool. Delegates to [method _water_cell].
func _apply_water(pos: Vector2i, cell: CellData) -> void:
	field_root._water_cell(pos, cell, field_root.water_add)
	if sfx_plantwater:
		sfx_plantwater.play()

## Attempts to plant the given seed.
## - Cell must be plantable
## - Seed must exist in inventory
func _apply_shovel(pos: Vector2i, cell: CellData, seed_type: String) -> void:
	if seed_type == "":
		return
	if not cell.can_plant():
		return
	var p := field_root.get_plant_by_name(seed_type)
	if p == null:
		return
	if not SeedInventory.try_consume_for_plant(seed_type):
		return
	cell.plant(seed_type, p.harvest_value)
	field_root.draw_plant(pos, cell.stage_idx)
	if sfx_ploptile:
			sfx_ploptile.play()

## Collects money, applies seed drop chance, and clears tile.
## WeatherRules can modify:
## - Price multiplier
## - Seed drop multiplier
## @param pos Tile coordinate.
## @param cell [CellData] to harvest.
func _harvest(pos: Vector2i, cell: CellData) -> void:
	var mods := WeatherRule.get_mods()
	var price_mult: float = max(0.0, float(mods.price_mult))
	var seed_drop_mult: float = max(0.0, float(mods.seed_drop_mult))
	# Money gain
	var base_value := cell.ripe_value
	var final_value := int(round(float(base_value) * price_mult))
	MoneyManager.add(final_value)
	# Seed drop
	var seed_name := cell.seed_type
	var p := field_root.get_plant_by_name(seed_name)
	if p != null:
		var rng := RandomNumberGenerator.new(); rng.randomize()
		var drop : float = clamp(float(p.seed_drop_chance) * seed_drop_mult, 0.0, 1.0)
		if rng.randf() < drop:
			SeedInventory.add(seed_name, 1)
	cell.clear_after_harvest()
	field_root.draw_plant(pos, -1)
	if sfx_harvest:
		sfx_harvest.play()
