extends RefCounted
class_name CellData

enum Soil { GRASS, DRY, WET }

var soil: int = Soil.GRASS

# Saturation
var saturation: int = 0
var saturation_max: int = 20

# Seed
var has_seed: bool = false
var seed_type: String = ""        
var stage_idx: int = -1          
var stage_ticks: int = 0          

var ripe_value: int = 0


# Life cycle
func reset() -> void:
	soil = Soil.GRASS
	saturation = 0
	saturation_max = 5
	has_seed = false
	seed_type = ""
	stage_idx = -1
	stage_ticks = 0
	ripe_value = 0

func clear_after_harvest() -> void:
	has_seed = false
	seed_type = ""
	stage_idx = -1
	stage_ticks = 0
	ripe_value = 0

# Soil / water
func make_dry() -> void:
	soil = Soil.DRY
	saturation = 0

# Returns true if soil state changed 
func water(amount: int) -> bool:
	if soil == Soil.GRASS:
		return false
	var before_soil := soil
	saturation = min(saturation + amount, saturation_max)
	if saturation > 0:
		soil = Soil.WET
	return soil != before_soil

# Evaporate some water, return true if soil changed to DRY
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
func can_plant() -> bool:
	return (not has_seed) and (soil == Soil.DRY or soil == Soil.WET)

func plant(seed_name: String, harvest_value: int) -> void:
	has_seed = true
	seed_type = seed_name
	stage_idx = 0
	stage_ticks = 0
	ripe_value = harvest_value

func can_grow() -> bool:
	return has_seed and stage_idx >= 0 and soil == Soil.WET

# Try to advance growth by 1 tick; 
# returns true if the stage index has just increased.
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
