extends Node
## MoneyManager: Centralized currency controller for the entire game.
## Tracks the player's total money and provides controlled operations for:
## - Setting money directly ([method set_amount])
## - Adding money ([method add])
## - Trying to spend money with validation ([method try_spend])

## Emitted whenever the total money amount changes.
signal money_changed(current: int)

## Internal money counter. Always kept >= 0.
var _money: int = 0

## Returns the current money amount.
## @return int
func current() -> int:
	return _money

## Sets money to a specific value.
## Emits [signal money_changed].
## @param amount New money value.
## @return void
func set_amount(amount: int) -> void:
	_money = max(0, amount)
	money_changed.emit(_money)

## Adds a positive or negative amount to the total.
## Emits [signal money_changed] if changed.
## @param amount Money to add (may be negative).
## @return void
func add(amount: int) -> void:
	if amount != 0:
		_money = max(0, _money + amount)
		money_changed.emit(_money)

## Attempts to spend a certain cost.
## If the player has enough money:
## - Deducts the cost
## - Emits [signal money_changed]
## - Returns true
## Otherwise returns false.
## @param cost Price to pay.
## @return bool Whether the payment succeeded.
func try_spend(cost: int) -> bool:
	if cost <= 0:
		return true
	if _money >= cost:
		_money -= cost
		money_changed.emit(_money)
		return true
	return false
