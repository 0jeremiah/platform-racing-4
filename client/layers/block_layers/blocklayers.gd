extends Node2D
class_name BlockLayers

signal layers_changed

@onready var block_layers_viewport_container = $BlockLayersViewportContainer
@onready var block_layers_viewport = $BlockLayersViewportContainer/BlockLayersViewport
@onready var art_layers_viewport_container = $BlockLayersViewportContainer/BlockLayersViewport/ArtLayersViewportContainer
@onready var art_layers_viewport = $BlockLayersViewportContainer/BlockLayersViewport/ArtLayersViewportContainer/ArtLayersViewport
@onready var art_layers = $BlockLayersViewportContainer/BlockLayersViewport/ArtLayersViewportContainer/ArtLayersViewport/ArtLayers

const ART_LAYER = preload("res://layers/artlayer.tscn")

var art_target_layer: String = ""


func _process(_delta: float):
	var main_camera = get_viewport().get_camera_2d()
	if main_camera:
		var window_size = get_viewport().get_visible_rect().size
		block_layers_viewport_container.size = window_size
		block_layers_viewport.size = window_size
		block_layers_viewport_container.offset_transform_scale = Vector2(1, 1) / main_camera.zoom
		block_layers_viewport_container.offset_transform_position = main_camera.get_screen_center_position() - (((window_size / main_camera.zoom) / 2) / block_layers_viewport_container.offset_transform_scale)
		art_layers_viewport_container.size = Vector2(Settings.tile_size)
		art_layers_viewport.size = Vector2(Settings.tile_size)
		art_layers_viewport_container.offset_transform_scale = Vector2(1, 1) * main_camera.zoom
		art_layers_viewport_container.offset_transform_position = (-main_camera.get_screen_center_position() * art_layers_viewport_container.offset_transform_scale) + ((window_size / 2) - (Vector2(Settings.tile_size) / 2))


func clear() -> void:
	for layer in art_layers.get_children():
		layer.free()
	emit_signal("layers_changed")


func set_target_art_layer(layer_name: String) -> void:
	art_target_layer = layer_name


func get_target_art_layer() -> String:
	if art_layers.get_child_count() == 0:
		art_target_layer = ""
		return art_target_layer
	if art_target_layer == "" || !art_layers.get_node(art_target_layer):
		art_target_layer = art_layers.get_child(0).name
	return art_target_layer


func add_art_layer(layer_name: String) -> ArtLayer:
	var layer = ART_LAYER.instantiate()
	layer.name = layer_name
	layer.set_layer_name(layer_name)
	art_layers.add_child(layer)
	return layer


func remove_art_layer(layer_name: String) -> void:
	var layer = art_layers.get_node(layer_name)
	if layer:
		if art_layers.get_child_count() - 1 > 0:
			if layer.get_index() > 0:
				set_target_art_layer(art_layers.get_child(layer.get_index() - 1).name)
			else:
				set_target_art_layer(art_layers.get_child(0).name)
		layer.free()
		if art_layers.get_child_count() == 0:
			set_target_art_layer(add_art_layer("Layer 1").name)


func _layers_loaded():
	emit_signal("layers_changed")
