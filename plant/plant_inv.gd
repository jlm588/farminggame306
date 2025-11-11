extends Resource
class_name PlanteInv

@export var plant_name: String = ""    
@export var atlas_per_stage: Array[Vector2i] = []  
@export var ticks_per_stage: Array[int] = []       
@export var harvest_value: int = 1                

@export var seed_cost: int = 1
@export_range(0.0, 1.0) var seed_drop_chance := 0.10 
