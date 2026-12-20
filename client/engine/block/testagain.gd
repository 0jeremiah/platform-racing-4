extends Node2D

@onready var drawer = $SubViewportContainer/SubViewport/Drawer
@onready var eraser = $SubViewportContainer/SubViewport/Eraser

var draw_lines = []
var erase_lines = []


func _ready() -> void:
	for i in range(5):
		var draw_packed_lines = PackedVector2Array()
		var erase_packed_lines = PackedVector2Array()
		var draw_vector = Vector2(randf_range(500.0, 1000.0), randf_range(500.0, 1000.0))
		draw_packed_lines.append(draw_vector)
		var draw_amount = randi_range(1, 4)
		for rand_draw_line in draw_amount:
			draw_packed_lines.append(Vector2(randf_range(-100.0, 100.0), randf_range(-100.0, 100.0)))
		drawer.lines.append(draw_packed_lines)
		var erase_vector = Vector2(randf_range(500.0, 1000.0), randf_range(500.0, 1000.0))
		erase_packed_lines.append(erase_vector)
		var erase_amount = randi_range(1, 4)
		for rand_erase_line in erase_amount:
			erase_packed_lines.append(Vector2(randf_range(-100.0, 100.0), randf_range(-100.0, 100.0)))
		eraser.lines.append(erase_packed_lines)
	queue_redraw()


func _draw() -> void:
	drawer.color = Color("FFFFFF7F")
	drawer._draw()
	#eraser._draw()
