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
