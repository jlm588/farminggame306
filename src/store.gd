class_name Store
extends Control
## Store: In-game shop UI for buying seeds.

## ItemList showing all available crops and their prices.
@onready var list: ItemList = $Panel/CenterContainer/VBoxContainer/List
## Buttons for buying 1 or 5 seeds.
@onready var buy1: Button = $Panel/CenterContainer/VBoxContainer/HBoxContainer/Buy1
@onready var buy5: Button = $Panel/CenterContainer/VBoxContainer/HBoxContainer/Buy5
## Label showing current money.
@onready var money_lbl: Label = $Panel/MoneyLabel
## Closes the store when pressed.
@onready var close_btn: Button = $Panel/CenterContainer/VBoxContainer/CloseBtn

## Opens the store and refreshes the item list.
func open() -> void:
	visible = true
	_refresh()

## Initializes UI state, connects button and data-change signals.
func _ready() -> void:
	visible = false
	buy1.pressed.connect(func(): _buy_selected(1))
	buy5.pressed.connect(func(): _buy_selected(5))
	close_btn.pressed.connect(func(): visible = false)
	# Money change
	MoneyManager.money_changed.connect(func(_c:int): _refresh())
	# Seed inventory change
	SeedInventory.seeds_changed.connect(_refresh)

## Rebuilds the seed list and updates money display.
## Each line in the list shows:
##   "<PlantName> | Quantity: <count> | Price: <seed_cost>"
func _refresh() -> void:
	list.clear()
	# Build list from CropDB
	for p: PlanteInv in CropDb.plant_inv:
		var p_name := p.plant_name
		var cnt := SeedInventory.get_count(p_name)
		var price := p.seed_cost
		list.add_item("%s  | Quantity: %d  | Price: %d" % [p_name, cnt, price])
	money_lbl.text = "Money: $%d" % MoneyManager.current()

## Returns the currently selected crop definition, or null if nothing is selected.
## @return PlanteInv or null.
func _selected_plant() -> PlanteInv:
	var idxs := list.get_selected_items()
	if idxs.is_empty():
		return null
	var i := idxs[0]
	return CropDb.plant_inv[i] if i < CropDb.plant_inv.size() else null

## Attempts to purchase the selected crop's seeds.
## - Calculates total price = seed_cost * amount
## - Uses [MoneyManager.try_spend]
## - On success, adds seeds to [SeedInventory] and refreshes the UI
## @param amount Number of seeds to buy.
func _buy_selected(amount: int) -> void:
	var p := _selected_plant()
	if p == null:
		return
	var price := p.seed_cost * amount
	if MoneyManager.try_spend(price):
		SeedInventory.add(p.plant_name, amount)
		_refresh()
