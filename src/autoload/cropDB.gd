extends Node
class_name CropDB
## CropDB: Global registry of all crop definitions.
## Stores an array of [PlanteInv] resources, each representing a crop type
## with its growth stages, timing, harvest value, seed cost, etc.
## Provides lookup by name through [method get_by_name].

## List of all crop definitions available in the game.
@export var plant_inv: Array[PlanteInv] = []

## Returns the crop definition whose [member PlanteInv.plant_name] matches [param n].
## @param n Crop name to search.
## @return PlanteInv or null if not found.
func get_by_name(n: String) -> PlanteInv:
	for p in plant_inv:
		if p.plant_name == n:
			return p
	return null
