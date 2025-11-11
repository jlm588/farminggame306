extends Resource
class_name WeatherDef

## WEATHER EFFECT
## SUNNY:
##     - Normal situation
## OVERCAST:
##     - Evaporation happens only once every N ticks (default: every 2 ticks).
##     - Crop growth is slowed by 10% (growth stage takes 1.1x longer).
## RAIN:
##     - Every tick adds extra water to each tile (rain_water_add).
## WINDY:
##     - Seed drop chance is multiplied by 1.5 during harvest.
## HEATWAVE:
##     - Evaporation rate is doubled: WET soil loses 2 saturation per tick.
##     - Crop sell price is multiplied by 1.2 (+20% value).


@export var id: StringName = &""     
@export var base_weight: int = 10    
@export var dur_min: float = 30.0  
@export var dur_max: float = 60.0    
@export var cooldown: float = 0.0    
