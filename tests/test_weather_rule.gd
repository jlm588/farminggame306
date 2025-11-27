extends "res://addons/gut/test.gd"

var rules: WeatherRules

func before_each():
	rules = WeatherRules.new()
	rules.rain_water_add = 3
	rules.overcast_evap_period = 2
	rules.overcast_growth_slow_pct = 0.1
	rules.windy_seed_mult = 1.5
	rules.heatwave_evap_mult = 2.0
	rules.heatwave_price_mult = 1.2


func test_rain_mods():
	var mods := rules.get_mods_for("RAIN")
	assert_eq(mods.auto_water_add, 3, "RAIN should auto water using rain_water_add")
	assert_eq(mods.evap_every_n_ticks, 1)
	assert_eq(mods.evap_amount, 1)
	assert_eq(mods.growth_need_mult, 1.0)
	assert_eq(mods.seed_drop_mult, 1.0)
	assert_eq(mods.price_mult, 1.0)


func test_overcast_mods():
	var mods := rules.get_mods_for("OVERCAST")
	assert_eq(mods.auto_water_add, 0)
	assert_eq(mods.evap_every_n_ticks, 2, "OVERCAST evaporation every N ticks")
	assert_almost_eq(mods.growth_need_mult, 1.1, 0.001, "OVERCAST should slow growth by +10%")
	assert_eq(mods.evap_amount, 1)
	assert_eq(mods.seed_drop_mult, 1.0)
	assert_eq(mods.price_mult, 1.0)


func test_windy_mods():
	var mods := rules.get_mods_for("WINDY")
	assert_eq(mods.auto_water_add, 0)
	assert_eq(mods.evap_every_n_ticks, 1)
	assert_eq(mods.evap_amount, 1)
	assert_almost_eq(mods.seed_drop_mult, 1.5, 0.001, "WINDY should multiply seed drop")
	assert_eq(mods.growth_need_mult, 1.0)
	assert_eq(mods.price_mult, 1.0)


func test_heatwave_mods():
	var mods := rules.get_mods_for("HEATWAVE")
	assert_eq(mods.auto_water_add, 0)
	assert_eq(mods.evap_every_n_ticks, 1)
	assert_eq(mods.evap_amount, 2, "HEATWAVE evaporation amount should follow heatwave_evap_mult (>=1)")
	assert_almost_eq(mods.price_mult, 1.2, 0.001, "HEATWAVE should increase price +20%")
	assert_eq(mods.growth_need_mult, 1.0)
	assert_eq(mods.seed_drop_mult, 1.0)


func test_unknown_weather_returns_defaults():
	var mods := rules.get_mods_for("UNKNOWN")
	assert_eq(mods.auto_water_add, 0)
	assert_eq(mods.evap_every_n_ticks, 1)
	assert_eq(mods.evap_amount, 1)
	assert_eq(mods.growth_need_mult, 1.0)
	assert_eq(mods.seed_drop_mult, 1.0)
	assert_eq(mods.price_mult, 1.0)
