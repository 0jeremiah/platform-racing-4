extends Node2D
class_name LevelLayers

signal layers_changed

@onready var art_layers_viewport_container = $ArtLayersViewportContainer
@onready var art_layers_viewport = $ArtLayersViewportContainer/ArtLayersViewport
@onready var art_layers = $ArtLayersViewportContainer/ArtLayersViewport/ArtLayers
@onready var map_layers = $MapLayers

const MAP_LAYER = preload("res://layers/maplayer.tscn")
const ART_LAYER = preload("res://layers/artlayer.tscn")

var all_start_options = []
var all_finish_blocks = []
var start_i = 0
var map_target_layer: String = ""
var art_target_layer: String = ""
var art_layers_position: Vector2 = Vector2(0.0, 0.0)
var art_layers_scale: Vector2 = Vector2(1.0, 1.0)


func _process(_delta: float):
	var main_camera = get_viewport().get_camera_2d()
	if main_camera:
		var window_size = get_viewport().get_visible_rect().size
		art_layers_viewport_container.size = window_size
		art_layers_viewport.size = window_size
		art_layers_viewport_container.offset_transform_scale = Vector2(1, 1) / main_camera.zoom
		art_layers_viewport_container.offset_transform_position = main_camera.get_screen_center_position() - (((window_size / main_camera.zoom) / 2) / art_layers_viewport_container.offset_transform_scale)
		art_layers_position = art_layers_viewport_container.global_position
		art_layers_scale = main_camera.zoom


func clear() -> void:
	for layer in map_layers.get_children():
		remove_map_layer(layer.name)
	for layer in art_layers.get_children():
		remove_art_layer(layer.name)
	all_start_options = []
	start_i = 0
	emit_signal("layers_changed")


func set_target_map_layer(layer_name: String) -> void:
	map_target_layer = layer_name


func set_target_art_layer(layer_name: String) -> void:
	art_target_layer = layer_name


func get_target_map_layer() -> String:
	if map_layers.get_child_count() == 0:
		map_target_layer = ""
		return map_target_layer
	if map_target_layer == "" || !map_layers.get_node(map_target_layer):
		map_target_layer = map_layers.get_child(0).name
	return map_target_layer


func get_target_art_layer() -> String:
	if art_layers.get_child_count() == 0:
		art_target_layer = ""
		return art_target_layer
	if art_target_layer == "" || !art_layers.get_node(art_target_layer):
		art_target_layer = art_layers.get_child(0).name
	return art_target_layer


func add_map_layer(layer_name: String) -> MapLayer:
	var layer = MAP_LAYER.instantiate()
	layer.name = layer_name
	layer.set_layer_name(layer_name)
	map_layers.add_child(layer)
	set_target_map_layer(layer.name)
	return layer


func add_art_layer(layer_name: String) -> ArtLayer:
	var layer = ART_LAYER.instantiate()
	layer.name = layer_name
	layer.set_layer_name(layer_name)
	art_layers.add_child(layer)
	layer.current_layers = self
	set_target_art_layer(layer.name)
	return layer


func remove_map_layer(layer_name: String) -> void:
	var layer = map_layers.get_node(layer_name)
	if layer:
		if map_layers.get_child_count() > 0:
			if layer.get_index() - 1 > 0:
				set_target_map_layer(map_layers.get_child(layer.get_index() - 1).name)
			else:
				set_target_map_layer(map_layers.get_child(0).name)
		layer.free()


func remove_art_layer(layer_name: String) -> void:
	var layer = art_layers.get_node(layer_name)
	if layer:
		if art_layers.get_child_count() > 0:
			if layer.get_index() - 1 > 0:
				set_target_art_layer(art_layers.get_child(layer.get_index() - 1).name)
			else:
				set_target_art_layer(art_layers.get_child(0).name)
		layer.free()


func calc_used_rect() -> void:
	for layer in map_layers.get_children():
		var tile_map_layer = layer.tile_map_layer
		var map_used_rect = tile_map_layer.get_used_rect()
		if Game.game:
			Game.game.set_used_rect(layer.name, map_used_rect)


func get_total_used_rect_in_z_axis(z_axis: int) -> Rect2i:
	var total_used_vector4 = Vector4i(0, 0, 0, 0)
	var compat_used_rects = []
	for layer in map_layers.get_children():
		if layer.z_axis == z_axis:
			compat_used_rects.append(layer.tile_map_layer.get_map_used_rect())
		for non_static_layer in layer.non_static_tile_map_layers.get_children():
			if non_static_layer is RotationController:
				for non_static_tile_map_layer in non_static_layer.get_children():
					compat_used_rects.append(non_static_tile_map_layer.get_map_used_rect())
	if !compat_used_rects.is_empty():
		total_used_vector4 = Vector4i(compat_used_rects[0].position.x, compat_used_rects[0].position.y, compat_used_rects[0].position.x + compat_used_rects[0].size.x, compat_used_rects[0].position.y + compat_used_rects[0].size.y)
		for used_rect in compat_used_rects:
			if used_rect.position.x < total_used_vector4.x:
				total_used_vector4.x = used_rect.position.x
			if used_rect.position.y < total_used_vector4.y:
				total_used_vector4.y = used_rect.position.y
		for used_rect in compat_used_rects:
			if used_rect.position.x + used_rect.size.x > total_used_vector4.z:
				total_used_vector4.z = used_rect.position.x + used_rect.size.x
			if used_rect.position.y + used_rect.size.y > total_used_vector4.w:
				total_used_vector4.w = used_rect.position.y + used_rect.size.y
	return Rect2i(total_used_vector4.x, total_used_vector4.y, abs(total_used_vector4.x - total_used_vector4.z), abs(total_used_vector4.y - total_used_vector4.w))


func spawn_mimics():
	for level_layer in map_layers.get_children():
		level_layer.tile_map_layer.spawn_mimics()
		for non_static_layer in level_layer.non_static_tile_map_layers.get_children():
			if non_static_layer is RotationController:
				for non_static_tile_map_layer in non_static_layer.get_children():
					non_static_tile_map_layer.spawn_mimics()


func spawn_gears():
	for level_layer in map_layers.get_children():
		level_layer.tile_map_layer.spawn_gears()


func get_all_blocks_with_id(block_id: String) -> Array:
	var blocks_with_this_id = []
	for level_layer in map_layers.get_children():
		var block_id_coords = level_layer.tile_map_layer.get_all_block_coords_by_id(block_id)
		for id_coords in block_id_coords:
			blocks_with_this_id.append({"tile_map_layer": level_layer.tile_map_layer, "coords": id_coords, "map_layer_name": str(level_layer.name)})
		for non_static_layer in level_layer.non_static_tile_map_layers.get_children():
			if non_static_layer is RotationController:
				for non_static_tile_map_layer in non_static_layer.get_children():
					var non_static_block_id_coords = non_static_layer.tile_map_layer.get_all_block_coords_by_id(block_id)
					for non_static_id_coords in non_static_block_id_coords:
						blocks_with_this_id.append({"tile_map_layer": non_static_layer.tile_map_layer, "coords": non_static_id_coords, "map_layer_name": str(non_static_tile_map_layer.name)})
	return blocks_with_this_id


func is_out_of_bounds(body: Node, oob_block_count: Vector2i = Vector2i(15, 15)) -> bool:
	var safe_oob_block_count = Vector2i(maxi(oob_block_count.x, 0), maxi(oob_block_count.y, 0))
	if not Game.game:
		return false
	var current_layer = Game.game.get_current_player_layer()
	if not current_layer:
		return false
	var body_depth = Helpers.get_depth(body)
	var map_used_rect = Game.game.get_total_used_rect_in_z_axis(body_depth)
	var rotated_vectors = [Vector2(map_used_rect.position.x, map_used_rect.position.y).rotated(body.rotation),
	Vector2(map_used_rect.position.x + map_used_rect.size.x, map_used_rect.position.y).rotated(body.rotation),
	Vector2(map_used_rect.position.x, map_used_rect.position.y + map_used_rect.size.y).rotated(body.rotation),
	Vector2(map_used_rect.position.x + map_used_rect.size.x, map_used_rect.position.y + map_used_rect.size.y).rotated(body.rotation)]
	var x_points = []
	var y_points = []
	for rotated_vector in rotated_vectors:
		x_points.append(rotated_vector.x)
		y_points.append(rotated_vector.y)
	x_points.sort()
	y_points.sort()
	#return Rect2i(int(x_points[0]), int(y_points[0]), int(abs(x_points[0] - x_points[3])), int(abs(y_points[0] - y_points[3])))
	
	var min_x = map_used_rect.position.x - safe_oob_block_count.x
	var max_x = map_used_rect.position.x + map_used_rect.size.x + safe_oob_block_count.x
	var min_y = map_used_rect.position.y - safe_oob_block_count.y
	var max_y = map_used_rect.position.y + map_used_rect.size.y + safe_oob_block_count.y
	
	var body_x_normalised = body.position.x / Settings.tile_size.x
	var body_y_normalised = body.position.y / Settings.tile_size.y

	return body_x_normalised < min_x or body_x_normalised > max_x or (body_y_normalised < min_y and body.rotation != 0) or body_y_normalised > max_y


func _layers_loaded():
	emit_signal("layers_changed")
