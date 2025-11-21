extends Node2D
class_name HighLighter

## Highlighter: Renders the tile highlight rectangle above the field.
@onready var field_root = get_parent()

## Sets z_index so that the rectangle is drawn above the tile maps.
func _ready() -> void:
	z_index = 100

## Queues redraw every frame so the highlight is always up-to-date.
## @param _delta Time since last frame (unused).
func _process(_delta: float) -> void:
	queue_redraw()
	
## Draws the highlighted rectangle if coordinates are valid.
func _draw() -> void:
	if field_root.rectPosX >= 0 and field_root.rectPosY >= 0:
		draw_rect(Rect2(field_root.rectPosX, field_root.rectPosY, 30, 30), Color.WHITE, false)
