extends Node
class_name WeatherRules
## WeatherRules: Central repository of gameplay modifiers driven by weather.


## RAIN: Amount of water added per tick to all tiles.
@export var rain_water_add: int = 2

## OVERCAST: Evaporation only happens every N ticks.
@export var overcast_evap_period: int = 2

## OVERCAST: Growth requires 10% additional time per stage.
@export var overcast_growth_slow_pct: float = 0.10

## WINDY: Multiplier to seed drop chance during harvest.
@export var windy_seed_mult: float = 1.5

## HEATWAVE: Evaporation increases by this multiplier each tick.
@export var heatwave_evap_mult: float = 1.5

## HEATWAVE: Harvest prices increase by this multiplier.
@export var heatwave_price_mult: float = 1.2

## Returns a dictionary describing gameplay modifiers for the active weather.
## @return Dictionary Weather-based gameplay modifiers.
func get_mods_for(id: String) -> Dictionary:
	var mods := {
		"auto_water_add": 0,
		"evap_every_n_ticks": 1,
		"evap_amount": 1,
		"growth_need_mult": 1.0,
		"seed_drop_mult": 1.0,
		"price_mult": 1.0,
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
	
## Returns a string describing the weather effect.
func get_brief_description(id: String) -> String:
	match id:
		"SUNNY":
			return "Normal conditions. Nothing special happens."
		"RAIN":
			return "Rain waters all tiles automatically."
		"OVERCAST":
			return "Evaporation is slower. Crops grow slightly slower."
		"WINDY":
			return "Higher chance to get extra seeds when harvesting."
		"HEATWAVE":
			return "Soil dries faster, but harvested crops sell for a higher price."
		_:
			return "No special effects."


func get_mods() -> Dictionary:
	return get_mods_for(WeatherManager.current())
