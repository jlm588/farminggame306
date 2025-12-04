extends Node
class_name Seed_Inventory
## SeedInventory: Centralized store of all seed counts.
##
## Maintains a dictionary mapping seed type → count.
## Provides operations to:
## - Initialize counts ([method ensure_initialized])
## - Query counts ([method get_count])
## - Add seeds ([method add])
## - Consume seeds for planting ([method try_consume_for_plant])

## Emitted whenever seed quantities change.
signal seeds_changed()

## Internal dictionary:
## { "Eggplant": 5, "Tomato": 5, ... }
var _counts: Dictionary = {}

## Ensures that each crop name exists in the inventory.
## Missing entries are created with [param default_count].
## Emits [signal seeds_changed].
## @param plant_names List of seed type names.
## @param default_count Default amount to assign if missing.
func ensure_initialized(plant_names: Array[String], default_count := 5) -> void:
	for p_name in plant_names:
		if not _counts.has(p_name):
			_counts[p_name] = default_count
	emit_signal("seeds_changed")

## Returns current count of a specific seed.
## @param seed_name Seed type key.
## @return int Count (0 if missing).
func get_count(seed_name: String) -> int:
	return int(_counts.get(seed_name, 0))

## Adds seeds of the given type.
## Emits [signal seeds_changed].
## @param seed_name Seed type.
## @param amount Amount to add.
func add(seed_name: String, amount: int) -> void:
	_counts[seed_name] = max(0, get_count(seed_name) + amount)
	emit_signal("seeds_changed")


## Attempts to consume exactly 1 seed for planting.
## Success:
##  - Deducts 1
##  - Emits [signal seeds_changed]
##  - Returns true
## Failure:
##  - Returns false
## @param seed_name Seed type.
## @return bool Whether a seed was consumed.
func try_consume_for_plant(seed_name: String) -> bool:
	if get_count(seed_name) >= 1:
		_counts[seed_name] -= 1
		emit_signal("seeds_changed")
		return true
	return false

## Returns a duplicated dictionary of all seed counts.
## Useful for debugging or UI display.
## @return Dictionary
func all_counts() -> Dictionary:
	return _counts.duplicate()
