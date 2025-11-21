extends Node
signal weather_changed(new_weather: String)

@export var auto_start: bool = true
@export var allow_repeat: bool = false
@export var use_weighted_random: bool = true

@export var weather_defs: Array[Resource] = []

var _current: StringName = &""
var _timer: Timer
var _last_start_time: Dictionary = {}  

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

func start() -> void:
	_schedule_next_from(_current)

func stop() -> void:
	_timer.stop()

func current() -> String:
	return str(_current)

func roll_now() -> void:
	_set_weather(_pick_next_id())
	_schedule_next_from(_current)

func force_weather(id: String) -> void:
	var sid := StringName(id)
	if _get_def(sid) == null:
		push_warning("Unknown weather id: %s" % id)
		return
	_set_weather(sid)
	_schedule_next_from(_current)


func _on_timeout() -> void:
	_set_weather(_pick_next_id())
	_schedule_next_from(_current)

func _set_weather(id: StringName) -> void:
	_current = id
	_last_start_time[_current] = Time.get_unix_time_from_system()
	emit_signal("weather_changed", str(_current))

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

func _get_def(id: StringName) -> WeatherDef:
	for res in weather_defs:
		if (res is WeatherDef) and (res as WeatherDef).id == id:
			return res as WeatherDef
	return null
