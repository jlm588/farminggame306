extends Resource
class_name WeatherDef
## WeatherDef: Defines configuration for a single weather type.
##
## This resource describes:
## - Weather identifier ([member id])
## - Base selection weight ([member base_weight])
## - Minimum and maximum duration ([member dur_min], [member dur_max])
## - Cooldown before the weather can occur again ([member cooldown])

## Unique identifier for this weather (e.g. "SUNNY", "RAIN", "OVERCAST").
@export var id: StringName = &""     

## Weight used for weighted random selection.
## Higher values increase the probability of selection.
@export var base_weight: int = 10    

## Minimum duration (seconds) that this weather can last.
@export var dur_min: float = 30.0  

## Maximum duration (seconds) that this weather can last.
@export var dur_max: float = 60.0    

## Cooldown period (seconds) required before this weather may occur again.
@export var cooldown: float = 0.0    
