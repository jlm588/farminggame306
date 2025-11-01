extends PanelContainer
class_name SeedBag

@onready var grid = $Padding/VBox/Center/Grid
@onready var seed_eggplant = $Padding/VBox/Center/Grid/Seed_Eggplant
@onready var seed_tomato = $Padding/VBox/Center/Grid/Seed_Tomato
@onready var seed_lemon = $Padding/VBox/Center/Grid/Seed_Lemon

signal seed_selected(seed_name: String)

func _ready():
	seed_eggplant.pressed.connect(func(): emit_signal("seed_selected", "Eggplant"))
	seed_tomato.pressed.connect(func(): emit_signal("seed_selected", "Tomato"))
	seed_lemon.pressed.connect(func(): emit_signal("seed_selected", "Lemon"))
