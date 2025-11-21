extends Node
class_name CropDB

@export var plant_inv: Array[PlanteInv] = []

func get_by_name(n: String) -> PlanteInv:
	for p in plant_inv:
		if p.plant_name == n:
			return p
	return null
