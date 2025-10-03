extends Control

enum Tool { NONE, HOE, WATER, SHOVEL }

@onready var field_root = $FieldRoot
@onready var seed_bag = $Inventory
@onready var money_label = $HUD/MoneyLabel

@onready var tool_hoe = $Tools/Tool_Hoe
@onready var tool_water = $Tools/Tool_Water
@onready var tool_shovel = $Tools/Tool_Shovel

@onready var eggplant_btn = $Inventory/Seed_Eggplant
@onready var tomato_btn = $Inventory/Seed_Tomato


var selected_tool: Tool = Tool.NONE     
var selected_seed_type: String = ""

func _ready() -> void:
	hide_seed_bag()
	update_money( field_root.money if "money" in field_root else 0 )
	field_root.money_changed.connect(update_money)
	
	tool_hoe.pressed.connect(func():
		selected_tool = Tool.HOE
		hide_seed_bag()
	)
	tool_water.pressed.connect(func():
		selected_tool = Tool.WATER	
		hide_seed_bag()
	)
	tool_shovel.pressed.connect(func():
		selected_tool = Tool.SHOVEL
		show_seed_bag()
	)
	eggplant_btn.pressed.connect(func():
		selected_seed_type = "Eggplant"
	)
	tomato_btn.pressed.connect(func():
		selected_seed_type = "Tomato"
	)
	
func hide_seed_bag() -> void:
	seed_bag.visible = false
	selected_seed_type = "" 

func show_seed_bag() -> void:
	seed_bag.visible = true
	
func update_money(current: int) -> void:
	if money_label:
		money_label.text = "$ %d" % current

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if selected_tool == Tool.NONE:
			return
		field_root.call("handle_click",
			get_viewport().get_mouse_position(),
			selected_tool,
			selected_seed_type
		)
