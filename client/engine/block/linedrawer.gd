extends Node2D

var lines: Array = []
var color: Color = Color("ffffff7f")
var width: float = 8.0


func _draw() -> void:
	for packed_vector2 in lines:
		draw_arc(packed_vector2[0], width / 4, packed_vector2[0].angle_to_point(packed_vector2[1]) + deg_to_rad(90.0), packed_vector2[0].angle_to_point(packed_vector2[1]) - deg_to_rad(90.0), 8, color, width)
		#draw_arc(packed_vector2[packed_vector2.size() - 1], width / 4, packed_vector2[packed_vector2.size() - 1].angle(), packed_vector2[packed_vector2.size() - 1].rotated(deg_to_rad(180.0)).angle(), 8, color, width)
		var draw_lines = PackedVector2Array()
		var stroke_position = Vector2(0.0, 0.0)
		var stroke_increment: int = 0
		while stroke_increment < packed_vector2.size():
			stroke_position += packed_vector2[stroke_increment]
			draw_lines.append(stroke_position)
			stroke_increment += 1
		draw_polyline(draw_lines, color, width, false)
