# res://systems/WeatherRules.gd
extends Node
class_name WeatherRules

## All tunable numbers for different weathers.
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

@export var rain_water_add: int = 2              # RAIN: auto water per tick

@export var overcast_evap_period: int = 2        # OVERCAST: evaporate every N ticks
@export var overcast_growth_slow_pct: float = 0.10  # OVERCAST: +10% time per stage

@export var windy_seed_mult: float = 1.5         # WINDY: seed drop chance x1.5

@export var heatwave_evap_mult: float = 1.5    # HEATWAVE: evaporation x1.5
@export var heatwave_price_mult: float = 1.2     # HEATWAVE: price x1.2


func get_mods() -> Dictionary:
	var id := WeatherManager.current()
	var mods := {
		"auto_water_add": 0,         # per tick extra water for all tiles
		"evap_every_n_ticks": 1,     # evaporate every N ticks
		"evap_amount": 1,            # how much saturation to remove on each evaporation
		"growth_need_mult": 1.0,     # multiply required ticks per growth stage
		"seed_drop_mult": 1.0,       # seed drop chance multiplier when harvesting
		"price_mult": 1.0,           # sell price multiplier
	}

	match id:
		"RAIN":
			mods.auto_water_add = rain_water_add
		"OVERCAST":
			mods.evap_every_n_ticks = max(1, overcast_evap_period)
			mods.growth_need_mult = 1.0 + max(0.0, overcast_growth_slow_pct)
		"WINDY":
			mods.seed_drop_mult = max(0.0, windy_seed_mult)
		"HEATWAVE":
			mods.evap_amount = max(1, heatwave_evap_mult)
			mods.price_mult = max(0.0, heatwave_price_mult)
		_:
			pass

	return mods
