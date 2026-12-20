extends Control

signal editor_event
signal control_event

const LAYER_ROW = preload("res://engine/layer_panel/layer_row.tscn")

@onready var layer_name_panel_popup = preload("res://engine/layer_panel/layer_name_panel/layer_name_panel_popup.gd")
@onready var new_button = $NewButton
@onready var move_up_button = $MoveUpButton
@onready var move_down_button = $MoveDownButton
@onready var set_anchor_button = $SetAnchorButton
@onready var layer_visibility_button = $LayerVisibilityButton
@onready var delete_button = $DeleteButton
@onready var row_holder = $RowContainer/RowHolder
@onready var light_settings_color_rect = $LightSettingsColorRect
@onready var dark_settings_color_rect = $DarkSettingsColorRect
@onready var settings_tab = $SettingsTab
@onready var layer_settings_scroll_container = $LayerSettingsScrollContainer
@onready var z_axis_box = $LayerSettingsScrollContainer/LayerSettings/ZAxisContainer/ZAxisBox
@onready var depth_box = $LayerSettingsScrollContainer/LayerSettings/DepthContainer/DepthBox
@onready var rotation_box = $LayerSettingsScrollContainer/LayerSettings/RotationContainer/RotationBox
@onready var alpha_box = $LayerSettingsScrollContainer/LayerSettings/AlphaContainer/AlphaBox
@onready var anchor_x_box = $LayerSettingsScrollContainer/LayerSettings/AnchorContainer/AnchorXBox
@onready var anchor_y_box = $LayerSettingsScrollContainer/LayerSettings/AnchorContainer/AnchorYBox
@onready var z_index_box = $LayerSettingsScrollContainer/LayerSettings/ZIndexContainer/ZIndexBox
@onready var block_effect_settings_container = $BlockEffectSettingsContainer
@onready var block_effect_settings = $BlockEffectSettingsContainer/BlockEffectSettings

var active: bool = false
var current_layers: Node2D
var current_editor = null
var show_layer_type: String = "blocks"
var opaque_layers: bool = true
var block_effects = {"teleport_color": false, "arrow_graphic": false, "move_arrow_graphic": false, "mimic_color1": false,
"mimic_color2": false}


func _ready():
	new_button.pressed.connect(_new_pressed)
	move_up_button.pressed.connect(_move_up_layer)
	move_down_button.pressed.connect(_move_down_layer)
	layer_visibility_button.pressed.connect(_change_layer_visibility)
	delete_button.pressed.connect(_delete_pressed)
	settings_tab.tab_changed.connect(_change_tab)
	var block_effects_keys = block_effects.keys()
	for child in block_effect_settings.get_child_count():
		if child < block_effects_keys.size() and block_effect_settings.get_child(child) is CheckBox:
			block_effect_settings.get_child(child).pressed.connect(_maybe_enable_block_effect.bind(child, block_effects_keys[child]))


func init(new_current_editor, new_layers: Node2D, new_show_layer_type: String) -> void:
	current_editor = new_current_editor
	current_layers = new_layers
	show_layer_type = new_show_layer_type
	if current_editor is LevelEditor:
		depth_box.init("float", "10.0", 0.0, 50.0)
		depth_box.return_line.connect(_depth_change)
		if show_layer_type == "art":
			z_axis_box.init("float", "10.0", 0, 50)
			z_axis_box.return_line.connect(_z_axis_change)
			z_index_box.init("int", "10", 0, 4096)
			z_index_box.return_line.connect(_z_index_change)
		else:
			z_axis_box.init("int", "10", 0, 16)
			z_axis_box.return_line.connect(_z_axis_change)
			z_index_box.init("int", "10", 0, 4096)
			z_index_box.return_line.connect(_z_index_change)
	elif current_editor is BlockEditor:
		var block_effects_keys = block_effects.keys()
		for child in block_effect_settings.get_child_count():
			if block_effect_settings.get_child(child) is CheckBox:
				block_effect_settings.get_child(child).pressed.connect(_maybe_enable_block_effect.bind(child, block_effects_keys[child]))
	if current_layers:
		current_layers.layers_changed.connect(_render)
	rotation_box.init("int", "0", 0, 359)
	rotation_box.return_line.connect(_rotation_change)
	alpha_box.init("int", "100", 0, 100)
	alpha_box.return_line.connect(_alpha_change)
	anchor_x_box.init("float", "0.0", -9999999.9, 99999999.9)
	anchor_x_box.return_line.connect(_anchor_x_change)
	anchor_y_box.init("float", "0.0", -9999999.9, 99999999.9)
	anchor_y_box.return_line.connect(_anchor_y_change)


func deactivate():
	active = false


func activate():
	active = true
	if current_layers != null and current_editor != null:
		_render()


func _render() -> void:
	if active:
		clear()
		new_button.disabled = true
		move_up_button.disabled = true
		move_down_button.disabled = true
		set_anchor_button.disabled = true
		delete_button.disabled = true
		var alpha_render = true
		var layer_array = []
		var target_layer = ""
		if current_editor.editor_menu.can_edit and show_layer_type == "blocks":
			layer_array = current_layers.map_layers.get_children()
			layer_array.reverse()
			target_layer = current_layers.get_target_map_layer()
			new_button.disabled = false
			delete_button.disabled = false
			if current_layers.map_layers.get_child_count() > 1 and current_layers.map_layers.get_node(target_layer).get_index() > 0:
				move_down_button.disabled = false
			if current_layers.map_layers.get_child_count() > 1 and current_layers.map_layers.get_node(target_layer).get_index() < current_layers.map_layers.get_child_count() - 1:
				move_up_button.disabled = false
		elif current_editor.editor_menu.can_edit and show_layer_type == "art":
			layer_array = current_layers.art_layers.get_children()
			layer_array.reverse()
			target_layer = current_layers.get_target_art_layer()
			new_button.disabled = false
			delete_button.disabled = false
			if current_layers.art_layers.get_child_count() > 1 and current_layers.art_layers.get_node(target_layer).get_index() > 0:
				move_down_button.disabled = false
			if current_layers.art_layers.get_child_count() > 1 and current_layers.art_layers.get_node(target_layer).get_index() < current_layers.art_layers.get_child_count() - 1:
				move_up_button.disabled = false
		var i: int = 0
		for layer in layer_array:
			if not (layer is MapLayer or layer is ArtLayer):
				continue
			i += 1
			var row = LAYER_ROW.instantiate()
			row.name = "LayerRow" + str(i)
			row.get_node("LayerNameButton").text = layer.layer_name
			row_holder.add_child(row)
			
			var layer_button = row.get_node("LayerNameButton")
			if current_editor.editor_menu.can_edit:
				layer_button.modulate.a = 1.0
				layer_button.pressed.connect(_row_pressed.bind(layer.name, layer_button))
				if target_layer == layer.name:
					layer_button.button_pressed = true
			else:
				layer_button.modulate.a = 0.5
		if alpha_render:
			render_layers()
		update_boxes()


func render_layers():
	var visible_layer_array = []
	var visible_target_layer = ""
	if "map_layers" in current_layers and show_layer_type == "blocks":
		visible_target_layer = current_layers.get_target_map_layer()
	elif "art_layers" in current_layers and show_layer_type == "art":
		visible_target_layer = current_layers.get_target_art_layer()
	if visible_target_layer != "":
		if "map_layers" in current_layers:
			visible_layer_array = current_layers.map_layers.get_children()
			visible_target_layer = current_layers.get_target_map_layer()
			for visible_layer in visible_layer_array:
				visible_layer.modulate.a = 1.0 if !opaque_layers or opaque_layers and show_layer_type == "blocks" and visible_target_layer == visible_layer.name else 0.5
		if "art_layers" in current_layers:
			visible_layer_array = current_layers.art_layers.get_children()
			visible_target_layer = current_layers.get_target_art_layer()
			for visible_layer in visible_layer_array:
				visible_layer.modulate.a = 1.0 if !opaque_layers or opaque_layers and show_layer_type == "art" and visible_target_layer == visible_layer.name else 0.5


func disable_box(box: LineEdit):
	box.editable = false
	box.selecting_enabled = false
	box.focus_mode = Control.FOCUS_NONE


func enable_box(box: LineEdit):
	box.editable = true
	box.selecting_enabled = true
	box.focus_mode = Control.FOCUS_CLICK


func update_boxes() -> void:
	var layer = null
	disable_box(z_axis_box)
	disable_box(depth_box)
	disable_box(rotation_box)
	disable_box(alpha_box)
	disable_box(anchor_x_box)
	disable_box(anchor_y_box)
	disable_box(z_index_box)
	settings_tab.visible = false
	for tab in settings_tab.tab_count:
		settings_tab.set_tab_disabled(tab, true)
	for child in block_effect_settings.get_child_count():
		if block_effect_settings.get_child(child) is CheckBox:
			block_effect_settings.get_child(child).disabled = true
	light_settings_color_rect.size.y = 205.0
	light_settings_color_rect.position.y = settings_tab.position.y
	if current_editor.editor_menu.can_edit:
		if show_layer_type == "blocks":
			layer = current_layers.map_layers.get_node(current_layers.get_target_map_layer())
		elif show_layer_type == "art":
			layer = current_layers.art_layers.get_node(current_layers.get_target_art_layer())
		if layer is MapLayer:
			enable_box(z_axis_box)
			z_axis_box._update_text(str(layer.z_axis))
			depth_box._update_text("10")
			enable_box(rotation_box)
			rotation_box._update_text(str(layer.tile_map_rotation))
			alpha_box._update_text("100")
			enable_box(anchor_x_box)
			anchor_x_box._update_text(str(layer.anchor.x))
			enable_box(anchor_y_box)
			anchor_y_box._update_text(str(layer.anchor.y))
			enable_box(z_index_box)
			z_index_box._update_text(str(layer.layer_z_index))
		if layer is ArtLayer:
			if current_editor is LevelEditor:
				enable_box(z_axis_box)
				z_axis_box._update_text(str(layer.z_axis))
				enable_box(depth_box)
				depth_box._update_text(str(layer.depth))
				enable_box(z_index_box)
				z_index_box._update_text(str(layer.z_index))
			elif current_editor is BlockEditor:
				z_index_box._update_text("10")
				for tab in settings_tab.tab_count:
					settings_tab.set_tab_disabled(tab, false)
				for child in block_effect_settings.get_child_count():
					if block_effect_settings.get_child(child) is CheckBox:
						block_effect_settings.get_child(child).disabled = false
						block_effect_settings.get_child(child).set_pressed_no_signal(false)
				var block_effects_keys = block_effects.keys()
				for child in block_effect_settings.get_child_count():
					if block_effects_keys[child] in layer.block_effect_settings and layer.block_effect_settings[block_effects_keys[child]] == true:
						block_effect_settings.get_child(child).set_pressed_no_signal(true)
			enable_box(rotation_box)
			rotation_box._update_text(str(round(layer.art_rotation)))
			enable_box(alpha_box)
			alpha_box._update_text(str(layer.alpha))
			enable_box(anchor_x_box)
			anchor_x_box._update_text(str(layer.anchor.x))
			enable_box(anchor_y_box)
			anchor_y_box._update_text(str(layer.anchor.y))
		if current_editor is BlockEditor:
			settings_tab.visible = true
			light_settings_color_rect.size.y -= settings_tab.size.y + 5
			light_settings_color_rect.position.y += settings_tab.size.y + 5
	dark_settings_color_rect.size.y = light_settings_color_rect.size.y - 10
	dark_settings_color_rect.position.y = light_settings_color_rect.position.y + 5
	layer_settings_scroll_container.size.y = dark_settings_color_rect.size.y
	layer_settings_scroll_container.position.y = dark_settings_color_rect.position.y
	block_effect_settings_container.size.y = dark_settings_color_rect.size.y
	block_effect_settings_container.position.y = dark_settings_color_rect.position.y


func _change_tab(new_index: int):
	layer_settings_scroll_container.visible = false
	block_effect_settings_container.visible = false
	if new_index == 1:
		block_effect_settings_container.visible = true
	else:
		layer_settings_scroll_container.visible = true


func clear() -> void:
	for child in row_holder.get_children():
		child.free()


func _show_layer_name_panel_popup(layer_name: String, layer_button: Button):
	PopupManager.add_custom_popup(layer_name_panel_popup, {"layer_name_panel_func": Callable(self, "_set_layer_name"), "layer_name": layer_name, "popup_global_position": Vector2(layer_button.global_position.x, layer_button.global_position.y), "layer_name_panel_size": layer_button.size}, self)


func _new_pressed():
	if active:
		if show_layer_type == "blocks":
			var i = current_layers.map_layers.get_child_count() + 1
			var new_name = "Layer " + str(i)
			while(current_layers.map_layers.get_node(new_name)):
				i += 1
				new_name = "Layer " + str(i)
			emit_signal("editor_event", {
				"type": EditorEvents.ADD_MAP_LAYER,
				"name": new_name
			})
			current_layers.set_target_map_layer(new_name)
			_render()
		elif show_layer_type == "art":
			var i = current_layers.art_layers.get_child_count() + 1
			var new_name = "Layer " + str(i)
			while(current_layers.art_layers.get_node(new_name)):
				i += 1
				new_name = "Layer " + str(i)
			emit_signal("editor_event", {
				"type": EditorEvents.ADD_ART_LAYER,
				"name": new_name
			})
			current_layers.set_target_art_layer(new_name)
			_render()


func _change_layer_visibility():
	opaque_layers = layer_visibility_button.button_pressed
	_render()


func _delete_pressed():
	if active:
		if show_layer_type == "blocks":
			emit_signal("editor_event", {
				"type": EditorEvents.DELETE_MAP_LAYER,
				"name": current_layers.get_target_map_layer()
			})
			_render()
		elif show_layer_type == "art":
			emit_signal("editor_event", {
				"type": EditorEvents.DELETE_ART_LAYER,
				"name": current_layers.get_target_art_layer()
			})
			_render()


func _move_up_layer():
	if active:
		if show_layer_type == "blocks":
			var layer = current_layers.map_layers.get_node(current_layers.get_target_map_layer())
			if layer.get_index() < current_layers.map_layers.get_child_count() - 1:
				current_layers.map_layers.move_child(layer, layer.get_index() + 1)
				_render()
		elif show_layer_type == "art":
			var layer = current_layers.art_layers.get_node(current_layers.get_target_art_layer())
			if layer.get_index() < current_layers.art_layers.get_child_count() - 1:
				current_layers.art_layers.move_child(layer, layer.get_index() + 1)
				_render()


func _move_down_layer():
	if active:
		if show_layer_type == "blocks":
			var layer = current_layers.map_layers.get_node(current_layers.get_target_map_layer())
			if layer.get_index() > 0:
				current_layers.map_layers.move_child(layer, layer.get_index() - 1)
				_render()
		elif show_layer_type == "art":
			var layer = current_layers.art_layers.get_node(current_layers.get_target_art_layer())
			if layer.get_index() > 0:
				current_layers.art_layers.move_child(layer, layer.get_index() - 1)
				_render()


func _row_pressed(layer_name: String, layer_button: Button):
	if active:
		if show_layer_type == "blocks":
			if current_layers.get_target_map_layer() == layer_name:
				var layer = current_layers.map_layers.get_node(current_layers.get_target_map_layer())
				_show_layer_name_panel_popup(layer.layer_name, layer_button)
			else:
				current_layers.set_target_map_layer(layer_name)
				emit_signal("control_event", {
					"type": EditorEvents.SELECT_MAP_LAYER,
					"layer_name": layer_name
				})
				_render()
		elif show_layer_type == "art":
			if current_layers.get_target_art_layer() == layer_name:
				var layer = current_layers.art_layers.get_node(current_layers.get_target_art_layer())
				_show_layer_name_panel_popup(layer.layer_name, layer_button)
			else:
				current_layers.set_target_art_layer(layer_name)
				emit_signal("control_event", {
					"type": EditorEvents.SELECT_ART_LAYER,
					"layer_name": layer_name
				})
				_render()


func _z_axis_change(new_z_axis: int):
	if active:
		if show_layer_type == "blocks" and new_z_axis != current_layers.map_layers.get_node(current_layers.get_target_map_layer()).z_axis:
			emit_signal("editor_event", {
				"type": EditorEvents.SET_MAP_LAYER_Z_AXIS,
				"layer_name": current_layers.get_target_map_layer(),
				"z_axis": new_z_axis
			})
		elif show_layer_type == "art" and new_z_axis != current_layers.art_layers.get_node(current_layers.get_target_art_layer()).z_axis:
			emit_signal("editor_event", {
				"type": EditorEvents.SET_ART_LAYER_Z_AXIS,
				"layer_name": current_layers.get_target_art_layer(),
				"z_axis": new_z_axis
			})


func _depth_change(new_depth: float):
	if active:
		if show_layer_type == "art" and new_depth != current_layers.art_layers.get_node(current_layers.get_target_art_layer()).depth:
			emit_signal("editor_event", {
				"type": EditorEvents.SET_ART_LAYER_DEPTH,
				"layer_name": current_layers.get_target_art_layer(),
				"depth": new_depth
			})


func _rotation_change(new_rotation: int):
	if active:
		if show_layer_type == "blocks" and new_rotation != current_layers.map_layers.get_node(current_layers.get_target_map_layer()).tile_map_rotation:
			emit_signal("editor_event", {
				"type": EditorEvents.SET_MAP_LAYER_ROTATION,
				"layer_name": current_layers.get_target_map_layer(),
				"rotation": new_rotation
			})
		elif show_layer_type == "art" and new_rotation != current_layers.art_layers.get_node(current_layers.get_target_art_layer()).art_rotation:
			emit_signal("editor_event", {
				"type": EditorEvents.SET_ART_LAYER_ROTATION,
				"layer_name": current_layers.get_target_art_layer(),
				"rotation": int(new_rotation)
			})


func _alpha_change(new_alpha: int):
	if active:
		if show_layer_type == "art" and new_alpha != current_layers.art_layers.get_node(current_layers.get_target_art_layer()).alpha:
			emit_signal("editor_event", {
				"type": EditorEvents.SET_ART_LAYER_ALPHA,
				"layer_name": current_layers.get_target_art_layer(),
				"alpha": new_alpha
			})


func _anchor_x_change(new_anchor_x: float):
	_anchor_change(Vector2(new_anchor_x, float(anchor_y_box.text)))


func _anchor_y_change(new_anchor_y: float):
	_anchor_change(Vector2(float(anchor_x_box.text), new_anchor_y))


func _anchor_change(new_anchor: Vector2):
	if active:
		if show_layer_type == "blocks" and new_anchor != current_layers.map_layers.get_node(current_layers.get_target_map_layer()).anchor:
			emit_signal("editor_event", {
				"type": EditorEvents.SET_MAP_LAYER_ANCHOR,
				"layer_name": current_layers.get_target_map_layer(),
				"anchor": {"x": new_anchor.x, "y": new_anchor.y}
			})
		elif show_layer_type == "art" and new_anchor != current_layers.art_layers.get_node(current_layers.get_target_art_layer()).anchor:
			emit_signal("editor_event", {
				"type": EditorEvents.SET_ART_LAYER_ANCHOR,
				"layer_name": current_layers.get_target_art_layer(),
				"anchor": {"x": new_anchor.x, "y": new_anchor.y}
			})


func _set_layer_name(new_layer_name: String):
	if active:
		if show_layer_type == "blocks" and current_layers.map_layers.get_node(current_layers.get_target_map_layer()).layer_name != new_layer_name:
			emit_signal("editor_event", {
				"type": EditorEvents.RENAME_MAP_LAYER,
				"layer_name": current_layers.get_target_map_layer(),
				"new_layer_name": new_layer_name
			})
			_render()
		elif show_layer_type == "art" and current_layers.art_layers.get_node(current_layers.get_target_art_layer()).layer_name != new_layer_name:
			emit_signal("editor_event", {
				"type": EditorEvents.RENAME_ART_LAYER,
				"layer_name": current_layers.get_target_art_layer(),
				"new_layer_name": new_layer_name
			})
			_render()


func _maybe_enable_block_effect(button_index: int, block_effect_key: String):
	if active:
		if block_effect_settings.get_child(button_index).button_pressed:
			block_effects[block_effect_key] = true
		else:
			block_effects[block_effect_key] = false
		var block_effects_keys = block_effects.keys()
		var enabled_block_effects = {}
		for key in block_effects_keys:
			if block_effects[key] == true:
				enabled_block_effects.get_or_add(key, block_effects[key])
		emit_signal("editor_event", {
			"type": EditorEvents.SET_ART_LAYER_BLOCK_EFFECTS,
			"layer_name": current_layers.get_target_art_layer(),
			"block_effect_settings": enabled_block_effects
		})


func _z_index_change(new_z_index: int):
	if active:
		if current_editor is LevelEditor and show_layer_type == "blocks" and current_layers.map_layers.get_node(current_layers.get_target_map_layer()).z_index != new_z_index:
			emit_signal("editor_event", {
				"type": EditorEvents.SET_MAP_LAYER_Z_INDEX,
				"layer_name": current_layers.get_target_map_layer(),
				"z_index": new_z_index
			})
			_render()
		elif current_editor is LevelEditor and show_layer_type == "art" and current_layers.art_layers.get_node(current_layers.get_target_art_layer()).z_index != new_z_index:
			emit_signal("editor_event", {
				"type": EditorEvents.SET_ART_LAYER_Z_INDEX,
				"layer_name": current_layers.get_target_art_layer(),
				"z_index": new_z_index
			})
			_render()
