extends Node2D
class_name BlockEncoder


func encode(block_settings: ConfigurableBlockSettings, block_layers: Node2D) -> Dictionary:
	var block_image = block_layers.art_layers_viewport.get_texture().get_image()
	var block = {
		"title": block_settings.title,
		"comment": block_settings.comment,
		"settings": block_settings.export_settings(),
		"custom_image": {
			"width" = block_image.get_width(),
			"height" = block_image.get_height(),
			"use_mipmaps" = block_image.has_mipmaps(),
			"format" = block_image.get_format(),
			"data" = block_image.get_data(),
			"art_layers" = []
		}
	}
	for group_layer in block_layers.art_layers.get_children():
		if group_layer is ArtLayer:
			var art_layer = {
				"name": group_layer.name,
				"lines": GeneralEncoder.encode_lines(group_layer.lines),
				"stamps": GeneralEncoder.encode_stamps(group_layer.stamps),
				"texts": GeneralEncoder.encode_texts(group_layer.texts),
				"rotation": group_layer.art_rotation,
				"alpha": group_layer.alpha,
				"anchor": {"x": group_layer.anchor.x, "y": group_layer.anchor.y},
				"block_effect_settings": group_layer.block_effect_settings
			}
			block.custom_image.art_layers.push_back(art_layer)
	return block
