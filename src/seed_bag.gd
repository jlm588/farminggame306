extends PanelContainer
class_name SeedBag
## SeedBag: UI panel showing all available seed types and their counts.

## Root grid that contains all seed buttons.
@onready var grid            = $Padding/VBox/Center/Grid
## Individual seed buttons.
@onready var seed_eggplant   = $Padding/VBox/Center/Grid/Seed_Eggplant
@onready var seed_tomato     = $Padding/VBox/Center/Grid/Seed_Tomato
@onready var seed_lemon      = $Padding/VBox/Center/Grid/Seed_Lemon
@onready var seed_corn       = $Padding/VBox/Center/Grid/Seed_Corn
@onready var seed_cucumber   = $Padding/VBox/Center/Grid/Seed_Cucumber
@onready var seed_grape      = $Padding/VBox/Center/Grid/Seed_Grape
@onready var seed_pear       = $Padding/VBox/Center/Grid/Seed_Pear
@onready var seed_potato     = $Padding/VBox/Center/Grid/Seed_Potato
@onready var seed_radish     = $Padding/VBox/Center/Grid/Seed_Radish
## Badge labels showing numeric seed counts on top of each button.
@onready var badge_eggplant: Label = $Padding/VBox/Center/Grid/Seed_Eggplant/Count
@onready var badge_tomato:   Label = $Padding/VBox/Center/Grid/Seed_Tomato/Count
@onready var badge_lemon:    Label = $Padding/VBox/Center/Grid/Seed_Lemon/Count
@onready var badge_corn:     Label = $Padding/VBox/Center/Grid/Seed_Corn/Count
@onready var badge_cucumber: Label = $Padding/VBox/Center/Grid/Seed_Cucumber/Count
@onready var badge_grape:    Label = $Padding/VBox/Center/Grid/Seed_Grape/Count
@onready var badge_pear:     Label = $Padding/VBox/Center/Grid/Seed_Pear/Count
@onready var badge_potato:   Label = $Padding/VBox/Center/Grid/Seed_Potato/Count
@onready var badge_radish:   Label = $Padding/VBox/Center/Grid/Seed_Radish/Count

## Emitted when the user selects a seed button with at least 1 seed available.
## The argument is the seed's name
signal seed_selected(seed_name: String)
## Mapping: Button → seed name.
var p_map: Dictionary = {}
## Mapping: Button → badge Label that shows the count.
var badge_map: Dictionary = {}

## Initializes button → seed mappings, connects button signals,
## and populates initial counts via [method refresh_counts].
func _ready():
	p_map = {
		seed_eggplant: "Eggplant",
		seed_tomato:   "Tomato",
		seed_lemon:    "Lemon",
		seed_corn:     "Corn",
		seed_cucumber: "Cucumber",
		seed_grape:    "Grape",
		seed_pear:     "Pear",
		seed_potato:   "Potato",
		seed_radish:   "Radish",
	}
	badge_map = {
		seed_eggplant: badge_eggplant,
		seed_tomato:   badge_tomato,
		seed_lemon:    badge_lemon,
		seed_corn:     badge_corn,
		seed_cucumber: badge_cucumber,
		seed_grape:    badge_grape,
		seed_pear:     badge_pear,
		seed_potato:   badge_potato,
		seed_radish:   badge_radish,
	}
	# Connect each button: only emit if there is at least 1 seed
	for b in p_map.keys():
		b.pressed.connect(func():
			var p_name: String = p_map[b]
			if SeedInventory.get_count(p_name) >= 1:
				emit_signal("seed_selected", p_name)
		)
	refresh_counts()

## Refreshes all badge labels and enables/disables seed buttons.
## - Badge shows the current count.
## - Button is disabled if count < 1.
func refresh_counts() -> void:
	for b in p_map.keys():
		var p_name: String = p_map[b]
		var cnt: int = SeedInventory.get_count(p_name)
		if badge_map.has(b) and badge_map[b]:
			var badge: Label = badge_map[b]
			badge.text = str(cnt)
		b.disabled = cnt < 1
