extends Node2D

@onready var field_root = get_parent()

func _ready() -> void:
	# Set a higher z_index than the tile map
	z_index = 100

func _process(_delta: float) -> void:
	# Queue the redraw command
	queue_redraw()
	
# Draw the highlighted rectangle if the coordinates are not empty
func _draw() -> void:
	if field_root.rectPosX >= 0 and field_root.rectPosY >= 0:
		draw_rect(Rect2(field_root.rectPosX, field_root.rectPosY, 30, 30), Color.WHITE, false)
