extends Control

@export var field_root_path: NodePath 
@onready var field_root: Node = get_node(field_root_path)

@onready var list: ItemList = $Panel/CenterContainer/VBoxContainer/List
@onready var buy1: Button = $Panel/CenterContainer/VBoxContainer/HBoxContainer/Buy1
@onready var buy5: Button = $Panel/CenterContainer/VBoxContainer/HBoxContainer/Buy5
@onready var money_lbl: Label = $Panel/MoneyLabel
@onready var close_btn: Button =$Panel/CenterContainer/VBoxContainer/CloseBtn

func open() -> void:
	visible = true
	_refresh()

func _ready() -> void:
	visible = false
	buy1.pressed.connect(func(): _buy_selected(1))
	buy5.pressed.connect(func(): _buy_selected(5))
	close_btn.pressed.connect(func(): visible = false)
	
	if field_root and field_root.has_signal("money_changed"):
		field_root.money_changed.connect(func(_c:int): _refresh())

	SeedInventory.seeds_changed.connect(_refresh)

func _refresh() -> void:
	list.clear()
	if not field_root:
		return
	for p: PlanteInv in field_root.plant_inv:
		var p_name := p.plant_name
		var cnt := SeedInventory.get_count(p_name)     
		var price := p.seed_cost
		list.add_item("%s  | Quantity: %d  | Price: %d" % [p_name, cnt, price])
	money_lbl.text = "Money: $%d" % int(field_root.money)


func _selected_plant() -> PlanteInv:
	var idxs := list.get_selected_items()
	if idxs.is_empty():
		return null
	var i := idxs[0]
	return field_root.plant_inv[i] if i < field_root.plant_inv.size() else null

func _buy_selected(amount: int) -> void:
	var p := _selected_plant()
	if p == null:
		return
	var price := p.seed_cost * amount
	if field_root.call("try_spend_money", price):
		SeedInventory.add(p.plant_name, amount)
		_refresh()
	else:
		return
