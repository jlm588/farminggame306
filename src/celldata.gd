extends RefCounted
class_name CellData

## CellData: Represents the complete state of a single tile in the farm grid.
## 
## Each CellData instance tracks:
## - Soil type ([enum Soil])
## - Water saturation
## - Optional planted crop (type, growth stage, ticks, and harvest value)
##
## @tutorial (Godot Resources): https://docs.godotengine.org/en/stable/classes/class_resource.html

## Soil state of the cell. 
enum Soil { GRASS, DRY, WET }
## Default soil state.
var soil: int = Soil.GRASS

## Current water saturation. Modified via [method water] and [method evaporate].
var saturation: int = 0
## Maximum saturation the tile can hold.
var saturation_max: int = 20
## Whether a seed is planted in this tile.
var has_seed: bool = false
## Name of the planted seed/crop. Empty when no seed is present.
var seed_type: String = ""       
## Current growth stage index. -1 means no crop.
var stage_idx: int = -1          
## Accumulated ticks toward the next growth stage.
var stage_ticks: int = 0          
## Value earned upon harvesting the crop at full maturity.
var ripe_value: int = 0

# Life cycle

## Resets the tile to its initial GRASS state.
## Clears seed, growth, saturation, and harvest information.
## @return void
func reset() -> void:
	soil = Soil.GRASS
	saturation = 0
	saturation_max = 5
	has_seed = false
	seed_type = ""
	stage_idx = -1
	stage_ticks = 0
	ripe_value = 0

## Clears all crop-related fields after harvesting.
## The soil state is unchanged.
## @return void
func clear_after_harvest() -> void:
	has_seed = false
	seed_type = ""
	stage_idx = -1
	stage_ticks = 0
	ripe_value = 0

# Soil / water

## Converts the tile to DRY soil and resets saturation.
## @return void
func make_dry() -> void:
	soil = Soil.DRY
	saturation = 0


## Applies water to the tile.
## If soil is GRASS, does nothing.
## @param amount Amount of water added.
## @return bool True if the soil type changed
func water(amount: int) -> bool:
	if soil == Soil.GRASS:
		return false
	var before_soil := soil
	saturation = min(saturation + amount, saturation_max)
	if saturation > 0:
		soil = Soil.WET
	return soil != before_soil

## Reduces saturation and may convert WET → DRY.
## @param amount Water lost due to evaporation.
## @return bool True if the soil became DRY this tick.
func evaporate(amount: int) -> bool:
	if soil != Soil.WET:
		return false
	if saturation <= 0:
		return false
	saturation = max(0, saturation - amount)
	if saturation <= 0:
		saturation = 0
		soil = Soil.DRY
		return true 
	return false

# Plant growth

## Checks whether a seed can be planted on this tile.
## Tile must be DRY or WET and must not already have a seed.
## @return bool
func can_plant() -> bool:
	return (not has_seed) and (soil == Soil.DRY or soil == Soil.WET)

## Plants a seed and initializes growth variables.
## @param seed_name Crop identifier.
## @param harvest_value Monetary reward when mature.
## @return void
func plant(seed_name: String, harvest_value: int) -> void:
	has_seed = true
	seed_type = seed_name
	stage_idx = 0
	stage_ticks = 0
	ripe_value = harvest_value

## Whether the planted crop is able to grow this tick.
## Growth requires: has seed, stage >= 0, and WET soil.
## @return bool
func can_grow() -> bool:
	return has_seed and stage_idx >= 0 and soil == Soil.WET

## Attempts to advance crop growth.
## Increases [member stage_ticks] and updates [member stage_idx] if enough ticks pass.
## @param plant_def The crop definition (PlanteInv resource).
## @param required_ticks Number of ticks required to progress one stage.
## @return bool True if the growth stage increased this tick.ased.
func advance_growth(plant_def: PlanteInv, required_ticks: int) -> bool:
	if not can_grow():
		return false
	if plant_def == null:
		return false
	var last_idx := plant_def.atlas_per_stage.size() - 1
	if stage_idx >= last_idx:
		return false
		
	stage_ticks += 1
	if stage_ticks >= required_ticks:
		stage_idx += 1
		stage_ticks = 0
		return true
	return false
