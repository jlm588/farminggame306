extends Node
signal money_changed(current: int)

var _money: int = 0

func current() -> int:
	return _money

func set_amount(amount: int) -> void:
	_money = max(0, amount)
	money_changed.emit(_money)

func add(amount: int) -> void:
	if amount != 0:
		_money = max(0, _money + amount)
		money_changed.emit(_money)

func try_spend(cost: int) -> bool:
	if cost <= 0:
		return true
	if _money >= cost:
		_money -= cost
		money_changed.emit(_money)
		return true
	return false
