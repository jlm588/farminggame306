extends Resource
class_name PlanteInv
## PlanteInv: Defines a crop type used by the farming system.
##
## This resource holds static configuration for a specific crop:
## - Name identifier ([member plant_name])
## - Sprite atlas frames for each growth stage ([member atlas_per_stage])
## - Required ticks per growth stage ([member ticks_per_stage])
## - Base harvest value ([member harvest_value])
## - Seed shop price ([member seed_cost])
## - Probability of dropping an extra seed upon harvest ([member seed_drop_chance])

## Name of the crop. Used to match cells, inventory, and store entries.
@export var plant_name: String = ""    

## Sprite atlas coordinates for each growth stage of the crop.
## Must match the number of growth stages defined by [member ticks_per_stage] + 1.
@export var atlas_per_stage: Array[Vector2i] = []  

## Number of ticks required for each stage to advance.
## Length must match [member atlas_per_stage] - 1.
@export var ticks_per_stage: Array[int] = []     

## Base monetary value earned when the crop is fully harvested.
@export var harvest_value: int = 1                

## Cost of purchasing one seed from the store.
@export var seed_cost: int = 1

## Chance (0.0–1.0) to drop one seed upon harvest.
## Modified by weather.
@export_range(0.0, 1.0) var seed_drop_chance := 0.10 
