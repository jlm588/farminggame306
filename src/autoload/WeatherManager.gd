extends Node
## WeatherManager: Central controller that schedules and selects weathers.
##
## Manages timed weather transitions using:
## - A configurable list of [WeatherDef] resources ([member weather_defs])
## - Weighted random selection
## - Optional cooldowns and repeat-prevention
##
## WeatherManager automatically:
## - Tracks the active weather
## - Determines its duration
## - Selects the next weather when duration expires
## - Emits [signal weather_changed]

## Emitted whenever the current weather changes.
## Provides the new weather ID as a string.
signal weather_changed(new_weather: String)

## Whether weather should begin automatically on startup.
@export var auto_start: bool = true

## If false, the same weather cannot repeat twice in a row.
@export var allow_repeat: bool = false

## If false, all weathers in the selection pool are chosen uniformly.
@export var use_weighted_random: bool = true

## Array of [WeatherDef] resources defining all possible weathers.
@export var weather_defs: Array[Resource] = []

## Currently active weather ID.
var _current: StringName = &""

## Internal timer controlling weather duration.
var _timer: Timer

## Dictionary mapping weather ID → timestamp of last start.
var _last_start_time: Dictionary = {}  

## Initializes the manager, timer, and first weather selection.
## Starts scheduling if [member auto_start] is enabled.
func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	add_child(_timer)
	_timer.timeout.connect(_on_timeout)
	if _current == &"": 
		for res in weather_defs:
			if res is WeatherDef and res.id != &"":
				_current = (res as WeatherDef).id
				break
		if _current == &"":
			_current = &"SUNNY" 
	emit_signal("weather_changed", str(_current))
	if auto_start:
		_schedule_next_from(_current)

## Starts scheduling the next transition from the current weather.
func start() -> void:
	_schedule_next_from(_current)

## Stops weather progression.
func stop() -> void:
	_timer.stop()

## Returns the current weather ID as a string.
## @return String
func current() -> String:
	return str(_current)

## Immediately rolls a new random weather and schedules its duration.
## @return void
func roll_now() -> void:
	_set_weather(_pick_next_id())
	_schedule_next_from(_current)

## Forces a specific weather ID to occur next, bypassing randomness.
## Ignores cooldown if manually triggered.
## Warns if the ID is unknown.
## @param id Weather identifier to force.
## @return void
func force_weather(id: String) -> void:
	var sid := StringName(id)
	if _get_def(sid) == null:
		push_warning("Unknown weather id: %s" % id)
		return
	_set_weather(sid)
	_schedule_next_from(_current)

# Called when timer expires, selecting and starting the next weather.
func _on_timeout() -> void:
	_set_weather(_pick_next_id())
	_schedule_next_from(_current)

## Applies the given weather ID as the current weather.
## Saves start time and emits [signal weather_changed].
## @param id Weather identifier to activate.
## @return void
func _set_weather(id: StringName) -> void:
	_current = id
	_last_start_time[_current] = Time.get_unix_time_from_system()
	emit_signal("weather_changed", str(_current))

## Schedules when the next weather transition will occur.
## Uses the WeatherDef's [member dur_min] and [member dur_max].
## @param id Current weather ID.
## @return void
func _schedule_next_from(id: StringName) -> void:
	var def := _get_def(id)
	var a := 30.0
	var b := 60.0
	if def != null:
		a = min(def.dur_min, def.dur_max)
		b = max(def.dur_min, def.dur_max)
	var rng := RandomNumberGenerator.new(); rng.randomize()
	var dur := rng.randf_range(a, b)
	_timer.wait_time = max(0.5, dur)
	_timer.start()

## Selects the next weather based on weight, cooldown, and repeat rules.
## @return StringName Chosen weather ID.
func _pick_next_id() -> StringName:
	var pool: Array = []
	var now := Time.get_unix_time_from_system()
	var forbid := _current if (not allow_repeat and weather_defs.size() > 1) else StringName(&"")
	for res in weather_defs:
		if not (res is WeatherDef):
			continue
		var def: WeatherDef = res
		var id := def.id
		if id == &"": continue
		if id == forbid: continue
		if def.cooldown > 0.0 and _last_start_time.has(id):
			var dt := now - int(_last_start_time[id])
			if dt < int(def.cooldown):
				continue
		if def.base_weight > 0:
			pool.append({"id": id, "weight": int(def.base_weight)})
	if pool.is_empty():
		for res in weather_defs:
			if not (res is WeatherDef):
				continue
			var def: WeatherDef = res
			var id := def.id
			if id == &"": continue
			if id == forbid: continue
			if def.base_weight > 0:
				pool.append({"id": id, "weight": int(def.base_weight)})
	if pool.is_empty():
		return _current 
	if not use_weighted_random:
		return pool[randi() % pool.size()]["id"]
	var total := 0
	for it in pool:
		total += int(it["weight"])
	if total <= 0:
		return pool[randi() % pool.size()]["id"]
	var rng := RandomNumberGenerator.new(); rng.randomize()
	var pick := rng.randi_range(1, total)
	var acc := 0
	for it in pool:
		acc += int(it["weight"])
		if pick <= acc:
			return it["id"]
	return pool.back()["id"]

## Returns the [WeatherDef] matching the given ID, or null.
## @param id Weather identifier.
## @return WeatherDef or null
func _get_def(id: StringName) -> WeatherDef:
	for res in weather_defs:
		if (res is WeatherDef) and (res as WeatherDef).id == id:
			return res as WeatherDef
	return null
