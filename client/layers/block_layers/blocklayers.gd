extends Node2D
class_name BlockLayers

signal layers_changed

#@onready var block_layers_viewport_container = $BlockLayersViewportContainer
#@onready var block_layers_viewport = $BlockLayersViewportContainer/BlockLayersViewport
@onready var checkered_bg_graphic = $CheckeredBGGraphic
@onready var art_layers_viewport_container = $ArtLayersViewportContainer
@onready var art_layers_viewport = $ArtLayersViewportContainer/ArtLayersViewport
@onready var art_layers = $ArtLayersViewportContainer/ArtLayersViewport/ArtLayers

const ART_LAYER = preload("res://layers/artlayer.tscn")

var art_target_layer: String = ""
var art_layers_position: Vector2 = Vector2(0.0, 0.0)
var art_layers_scale: Vector2 = Vector2(1.0, 1.0)


func _process(_delta: float):
	var main_camera = get_viewport().get_camera_2d()
	if main_camera:
		art_layers_viewport_container.size = Vector2(Settings.tile_size)
		art_layers_viewport.size = Vector2(Settings.tile_size)
		art_layers_viewport_container.offset_transform_scale = Vector2(2, 2)
		art_layers_position = -((Vector2(Settings.tile_size) / main_camera.zoom) / 2)
		art_layers_scale = Vector2(0.5, 0.5)
		art_layers_viewport_container.offset_transform_position = -Vector2(Settings.tile_size) / 2


func clear() -> void:
	for layer in art_layers.get_children():
		remove_art_layer(layer.name)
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
	layer.current_layers = self
	set_target_art_layer(layer.name)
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


func _layers_loaded():
	emit_signal("layers_changed")
