extends Node
signal seeds_changed()

# { "Eggplant": 5, "Tomato": 5, "Lemon": 5, ... }
var _counts: Dictionary = {}

func ensure_initialized(plant_names: Array[String], default_count := 5) -> void:
	for p_name in plant_names:
		if not _counts.has(p_name):
			_counts[p_name] = default_count
	emit_signal("seeds_changed")

func get_count(seed_name: String) -> int:
	return int(_counts.get(seed_name, 0))

func add(seed_name: String, amount: int) -> void:
	_counts[seed_name] = max(0, get_count(seed_name) + amount)
	emit_signal("seeds_changed")

func try_consume_for_plant(seed_name: String) -> bool:
	if get_count(seed_name) >= 1:
		_counts[seed_name] -= 1
		emit_signal("seeds_changed")
		return true
	return false

func all_counts() -> Dictionary:
	return _counts.duplicate()
