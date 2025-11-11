extends PanelContainer
class_name SeedBag

@onready var grid = $Padding/VBox/Center/Grid
@onready var seed_eggplant = $Padding/VBox/Center/Grid/Seed_Eggplant
@onready var seed_tomato = $Padding/VBox/Center/Grid/Seed_Tomato
@onready var seed_lemon = $Padding/VBox/Center/Grid/Seed_Lemon

@onready var badge_eggplant: Label = $Padding/VBox/Center/Grid/Seed_Eggplant/Count
@onready var badge_tomato: Label = $Padding/VBox/Center/Grid/Seed_Tomato/Count
@onready var badge_lemon: Label = $Padding/VBox/Center/Grid/Seed_Lemon/Count

signal seed_selected(seed_name: String)
var p_map: Dictionary = {}
var badge_map: Dictionary = {}

func _ready():
	p_map = {
		seed_eggplant: "Eggplant",
		seed_tomato: "Tomato",
		seed_lemon: "Lemon",
	}
	badge_map = {
		seed_eggplant: badge_eggplant,
		seed_tomato:   badge_tomato,
		seed_lemon:    badge_lemon,
	}

	for b in p_map.keys():
		b.pressed.connect(func():
			var p_name: String = p_map[b]
			if SeedInventory.get_count(p_name) >= 1:
				emit_signal("seed_selected", p_name)
		)

	refresh_counts()

func refresh_counts() -> void:
	for b in p_map.keys():
		var p_name: String = p_map[b]
		var cnt: int = SeedInventory.get_count(p_name)

		if badge_map.has(b) and badge_map[b]:
			var badge: Label = badge_map[b]
			badge.text = str(cnt)
			
		b.disabled = cnt < 1
