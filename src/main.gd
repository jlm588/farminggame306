extends Control

enum Tool { NONE, HOE, WATER, SHOVEL }

@onready var field_root: Node = $FieldRoot
@onready var tool_hoe: Button = $Tools/Tool_Hoe
@onready var tool_water: Button = $Tools/Tool_Water
@onready var tool_shovel: Button = $Tools/Tool_Shovel
@onready var eggplant_btn: Button = $Inventory/Seed_Eggplant
@onready var tomato_btn: Button = $Inventory/Seed_Tomato


var selected_tool: Tool = Tool.NONE     
var selected_seed_type: String = ""

func _ready() -> void:
	tool_hoe.pressed.connect(func():
		selected_tool = Tool.HOE
	)
	tool_water.pressed.connect(func():
		selected_tool = Tool.WATER	
	)
	tool_shovel.pressed.connect(func():
		selected_tool = Tool.SHOVEL
	)
	eggplant_btn.pressed.connect(func():
		selected_seed_type = "Eggplant"
	)
	tomato_btn.pressed.connect(func():
		selected_seed_type = "Tomato"
	)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if selected_tool == Tool.NONE:
			return
		field_root.call("handle_click",
			get_viewport().get_mouse_position(),
			selected_tool,
			selected_seed_type
		)
