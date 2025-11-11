extends Node
signal weather_changed(new_weather: String)


@export var auto_start: bool = true                
@export var interval_seconds: float = 30.0         
@export var allow_repeat: bool = false             
@export var use_weighted_random: bool = true       


var WEATHERS: Array[Dictionary] = [
	{"id": "SUNNY",    "weight": 60},
	{"id": "OVERCAST", "weight": 25},
	{"id": "RAIN",     "weight": 15},
]

var _current: String = "SUNNY"
var _timer: Timer

func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = false
	_timer.wait_time = max(1.0, interval_seconds)
	add_child(_timer)
	_timer.timeout.connect(_on_timeout)

	if auto_start:
		start()

func start() -> void:
	_timer.start()

func stop() -> void:
	_timer.stop()

func set_interval(seconds: float) -> void:
	interval_seconds = max(1.0, seconds)
	if _timer:
		_timer.wait_time = interval_seconds

func roll_now() -> void:
	_set_weather(_pick_weather_id())


func force_weather(id: String) -> void:
	if not _has_weather(id):
		push_warning("Unknown weather id: %s" % id)
		return
	_set_weather(id)

func current() -> String:
	return _current

func add_or_update_weather(id: String, weight: int) -> void:
	var idx := _find_weather_index(id)
	if idx >= 0:
		WEATHERS[idx]["weight"] = weight
	else:
		WEATHERS.append({"id": id, "weight": weight})

func _on_timeout() -> void:
	_set_weather(_pick_weather_id())

func _set_weather(id: String) -> void:
	_current = id
	emit_signal("weather_changed", _current)

func _pick_weather_id() -> String:
	if WEATHERS.is_empty():
		return _current

	var pool := WEATHERS.duplicate()
	if not allow_repeat and pool.size() > 1:
		var idx := _find_weather_index(_current)
		if idx >= 0:
			pool.remove_at(idx)

	if not use_weighted_random:
		return pool[randi() % pool.size()]["id"]

	var total := 0
	for item in pool:
		total += int(item.get("weight", 1))

	if total <= 0:
		return pool[randi() % pool.size()]["id"]

	var rng := RandomNumberGenerator.new(); rng.randomize()
	var pick := rng.randi_range(1, total)
	var acc := 0
	for item in pool:
		acc += int(item.get("weight", 1))
		if pick <= acc:
			return String(item["id"])
	return String(pool.back()["id"])

func _has_weather(id: String) -> bool:
	return _find_weather_index(id) >= 0

func _find_weather_index(id: String) -> int:
	for i in WEATHERS.size():
		if String(WEATHERS[i].get("id","")) == id:
			return i
	return -1
