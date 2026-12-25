extends Control

signal object_moved
signal object_deleted
signal object_resized
signal object_text_edited
signal object_settings_changed

@onready var localizer = $Localizer
@onready var gui_touchbox = $GUITouchbox # is here so cursor touches gui and doesn't act weird.
@onready var scaler = $Scaler
@onready var positioner = $Scaler/Positioner
@onready var select_rect = $Scaler/Positioner/SelectRect
@onready var move_button = $Scaler/Positioner/MoveButton
@onready var edit_text_color_rect = $Scaler/Positioner/EditTextColorRect
@onready var edit_text_rect = $Scaler/Positioner/EditTextRect
@onready var edit_text = $Scaler/Positioner/EditText
@onready var buttons = $Buttons

var delete_enabled: bool = true
var resize_enabled: bool = true
var settings_enabled: bool = true
var text_enabled: bool = true
var button_list: Array = [delete_enabled, resize_enabled, settings_enabled, text_enabled]
var enabled_list: Array = [true, true, true, true]
var button_colors: Array = [Color("ff4b00"), Color("1fcf1f"), Color("ff8a21"), Color("7b31f9")]
var position_list: Array = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
var object_info: Dictionary = {"type": "", "node": null, "position": Vector2(0.0, 0.0), "rotation": 0.0, "offset": Vector2(0.0, 0.0),
"size": Vector2(0.0, 0.0), "scale": Vector2(0.0, 0.0), "text": null, "layer": null, "settings": null}
var settings_popup_script: Script = null
var settings_popup_init_params: Dictionary = {}
var mode : String = "idle"
var old_position : Vector2
var old_scale : Vector2
var old_mouse_position : Vector2
var current_layers = null
var layer_scale = 1.0
var layer_depth = 1.0
var layer_rotation = 0.0
var layer_anchor = Vector2(0.0, 0.0)
var layer_offset_transform_position = Vector2(0.0, 0.0)


#set_object_info({"type": "block", "node": example_node, "position": example_node.position,
	#"rotation": example_node.rotation_degrees, "offset": example_node.offset, "size": example_node.texture.region.size,
	#"scale": example_node.scale, "text": null, "layer": null, "settings": null)


func _ready() -> void:
	var viewport = get_viewport()
	if viewport:
		viewport.gui_focus_changed.connect(_check_focus)
	offset_transform_enabled = true
	offset_transform_pivot_ratio = Vector2(0.0, 0.0)
	offset_transform_visual_only = false
	for button_node in buttons.get_child_count():
		for button in buttons.get_child(button_node).get_children():
			if button is Button:
				if button.get_parent().name == "DeleteButton":
					button.button_down.connect(delete_object)
				elif button.get_parent().name == "ResizeButton":
					button.button_down.connect(resize_object)
				elif button.get_parent().name == "EditButton":
					button.button_down.connect(edit_object_text)
				elif button.get_parent().name == "SettingsButton":
					button.button_down.connect(show_object_settings)
	move_button.button_down.connect(move_object)


func _physics_process(_delta: float) -> void:
	layer_scale = 1.0
	layer_rotation = 0.0
	layer_anchor = Vector2(0.0, 0.0)
	layer_offset_transform_position = Vector2(0.0, 0.0)
	if object_info.layer and (object_info.layer is MapLayer or object_info.layer is ArtLayer):
		if object_info.layer is MapLayer:
			layer_scale = object_info.layer.get_layer_scale()
			layer_rotation = object_info.layer.tile_map_rotation
			layer_anchor = object_info.layer.anchor
		elif object_info.layer is ArtLayer:
			layer_scale = object_info.layer.get_layer_scale()
			layer_depth = object_info.layer.get_layer_depth()
			layer_rotation = object_info.layer.art_rotation
			layer_anchor = object_info.layer.anchor
			layer_offset_transform_position = object_info.layer.offset_transform_position
	var camera = get_viewport().get_camera_2d()
	if camera:
		gui_touchbox.size = get_viewport().get_visible_rect().size / camera.zoom
		gui_touchbox.global_position = camera.get_screen_center_position() - ((get_viewport().get_visible_rect().size / 2) / camera.zoom)
	gui_touchbox.visible = false
	if object_info.type != "block" and (mode == "move" or mode == "resize"):
		gui_touchbox.visible = true
	if object_info.node:
		if mode == "resize" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var safe_scale_x = 1.0 if scaler.scale.x == 0.0 else scaler.scale.x
			var safe_scale_y = 1.0 if scaler.scale.y == 0.0 else scaler.scale.y
			var mouse_difference = object_info.layer.get_local_mouse_position().rotated(deg_to_rad(-layer_rotation)) - old_mouse_position
			var new_scale_x: float = 0.0000000001
			if (mouse_difference.x + (object_info.size.x * old_scale.x)) / (object_info.size.x * old_scale.x) != 0.0:
				new_scale_x = (mouse_difference.x + (object_info.size.x * old_scale.x)) / (object_info.size.x * old_scale.x)
			var new_scale_y: float = 0.0000000001
			if (mouse_difference.y + (object_info.size.y * old_scale.y)) / (object_info.size.y * old_scale.y) != 0.0:
				new_scale_y = (mouse_difference.y + (object_info.size.y * old_scale.y)) / (object_info.size.y * old_scale.y)
			var new_scale: Vector2 = Vector2(1, 1)
			if Input.is_action_pressed("shift"):
				if new_scale_x >= new_scale_y:
					new_scale = Vector2(new_scale_x, new_scale_x)
				else:
					new_scale = Vector2(new_scale_y, new_scale_y)
			else:
				new_scale = Vector2(new_scale_x, new_scale_y)
			object_info.scale = old_scale * new_scale
			object_info.node.self_modulate.a = 0.75
			grab_focus()
		elif mode == "move" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var mouse_position = Vector2(0.0, 0.0) if object_info.layer == null else object_info.layer.get_local_mouse_position().rotated(deg_to_rad(-layer_rotation)) * layer_scale
			var safe_scale_x = 1.0 if scaler.scale.x == 0.0 else scaler.scale.x
			var safe_scale_y = 1.0 if scaler.scale.y == 0.0 else scaler.scale.y
			var position_x: float = mouse_position.x - old_mouse_position.x
			var position_y: float = mouse_position.y - old_mouse_position.y
			object_info.position = Vector2(old_position.x + (position_x / safe_scale_x), old_position.y + (position_y / safe_scale_y))
			object_info.node.position = object_info.position
			object_info.node.self_modulate.a = 0.75
			move_button.global_position = object_info.position
			grab_focus()
		elif mode == "text" and edit_text.has_focus():
			edit_text.size = Vector2(0, 0)
		else:
			update_object_box()
		update_display()
		process_buttons()
		visible = true
	else:
		visible = false
		select_rect.visible = false
		buttons.visible = false
		if object_info.node:
			object_info.node.visible = true
		move_button.visible = false
		edit_text.visible = false
		edit_text_color_rect.visible = false
		edit_text_rect.visible = false


func clear() -> void:
	reset_enabled_buttons()
	reset_object_info()
	reset_settings_popup()


func reset_enabled_buttons():
	enabled_list = [false, false, false, false]


func set_enabled_buttons(new_delete_enabled: bool = false, new_resize_enabled: bool = false,
new_options_enabled: bool = false, new_text_enabled: bool = false):
	reset_enabled_buttons()
	enabled_list = [new_delete_enabled, new_resize_enabled, new_options_enabled, new_text_enabled]


func reset_object_info() -> void:
	object_info = {"type": "", "node": null, "position": Vector2(0.0, 0.0), "rotation": 0.0, "offset": Vector2(0.0, 0.0),
	"size": Vector2(0.0, 0.0), "scale": Vector2(0.0, 0.0), "text": null, "layer": null, "settings": null}


func set_object_info(new_object_info: Dictionary):
	reset_object_info()
	if new_object_info.has("type"):
		object_info.type = new_object_info.type
	if new_object_info.has("node"):
		object_info.node = new_object_info.node
	if new_object_info.has("position"):
		object_info.position = new_object_info.position
	if new_object_info.has("rotation"):
		object_info.rotation = new_object_info.rotation
	if new_object_info.has("offset"):
		object_info.offset = new_object_info.offset
	if new_object_info.has("size"):
		object_info.size = new_object_info.size
	if new_object_info.has("scale"):
		object_info.scale = new_object_info.scale
	if new_object_info.has("text"):
		object_info.text = new_object_info.text
	if new_object_info.has("layer"):
		object_info.layer = new_object_info.layer
	if new_object_info.has("settings"):
		object_info.settings = new_object_info.settings
	grab_focus()


func reset_settings_popup() -> void:
	settings_popup_script = null
	settings_popup_init_params = {}


func set_settings_popup(new_settings_popup_script: Script, new_settings_popup_init_params: Dictionary):
	reset_settings_popup()
	settings_popup_script = new_settings_popup_script
	settings_popup_init_params = new_settings_popup_init_params


func update_display():
	var camera_zoom = Vector2(1.0, 1.0)
	var camera_scale = 1.0
	var camera = get_viewport().get_camera_2d()
	if camera:
		camera_zoom = camera.zoom
		if "camera_zoom" in camera:
			camera_scale = camera.camera_zoom
	if object_info.node != null:
		var display_size = Vector2(1, 1)
		var display_scale = Vector2(1, 1)
		if object_info.type == "text" and object_info.text != null and "text_box" in object_info.node:
			display_size = Vector2(object_info.node.text_box.size.x * abs(object_info.node.scale.x), object_info.node.text_box.size.y * abs(object_info.node.scale.y))
			display_scale = Vector2(abs(object_info.node.scale.x) / object_info.node.scale.x, abs(object_info.node.scale.y) / object_info.node.scale.y)
		else:
			display_size = Vector2(object_info.size.x * abs(object_info.scale.x), object_info.size.y * abs(object_info.scale.y))
			display_scale = Vector2(abs(object_info.scale.x) / object_info.scale.x, abs(object_info.scale.y) / object_info.scale.y)
		object_info.node.scale = object_info.scale
		select_rect.size = display_size
		select_rect.scale = display_scale
		var safe_layer_scale = 1.0 if layer_scale == 0.0 else layer_scale
		select_rect.border_width = (3.0 / safe_layer_scale) / camera_scale
		move_button.size = display_size
		move_button.scale = display_scale
		edit_text.size = object_info.size
		edit_text.scale = object_info.scale
		edit_text_color_rect.size = Vector2(edit_text.size.x * abs(edit_text.scale.x), edit_text.size.y * abs(edit_text.scale.y))
		edit_text_color_rect.scale = Vector2(abs(edit_text.scale.x) / edit_text.scale.x, abs(edit_text.scale.y) / edit_text.scale.y)
		edit_text_rect.size = Vector2(edit_text.size.x * abs(edit_text.scale.x), edit_text.size.y * abs(edit_text.scale.y))
		edit_text_rect.scale = Vector2(abs(edit_text.scale.x) / edit_text.scale.x, abs(edit_text.scale.y) / edit_text.scale.y)
		if mode == "text" and object_info.type == "text" and object_info.has("text"):
			display_size = Vector2(edit_text.size.x * abs(edit_text.scale.x), edit_text.size.y * abs(edit_text.scale.y))
			display_scale = Vector2(abs(edit_text.scale.x) / edit_text.scale.x, abs(edit_text.scale.y) / edit_text.scale.y)
		position_buttons(display_size * scaler.scale, display_scale * scaler.scale, camera_zoom)
		buttons.position = positioner.position * scaler.scale


func position_buttons(rect_size: Vector2, rect_scale: Vector2, camera_zoom: Vector2 = Vector2(1.0, 1.0)) -> void:
	var button_counter: int = 0
	for button in buttons.get_child_count():
		if !(buttons.get_child(button).name == "EditButton" and mode == "text") and enabled_list.get(button) != null and enabled_list[button] == true:
			buttons.get_child(button).position = Vector2((rect_size.x * (abs(rect_scale.x) / rect_scale.x)) * position_list[button_counter].x - buttons.get_child(button).size.x / 2, (rect_size.y * (abs(rect_scale.y) / rect_scale.y)) * position_list[button_counter].y - buttons.get_child(button).size.y / 2)
			buttons.get_child(button).scale = Vector2(1.0, 1.0) / camera_zoom
			buttons.get_child(button).visible = true
			button_counter += 1
		else:
			buttons.get_child(button).visible = false


func process_buttons() -> void:
	for button_node in buttons.get_child_count():
		for button in buttons.get_child(button_node).get_children():
			if button is Button:
				var control_node: Control
				if button.is_hovered() and !button.button_pressed:
					if buttons.get_child(button_node).has_node("SmallColorRect"):
						control_node = buttons.get_child(button_node).get_node("SmallColorRect")
						control_node.scale = Vector2(1.5, 1.5)
					if buttons.get_child(button_node).has_node("LargeColorRect"):
						control_node = buttons.get_child(button_node).get_node("LargeColorRect")
						control_node.color = button_colors[button_node]
						control_node.scale = Vector2(1.5, 1.5)
					if buttons.get_child(button_node).has_node("SmallTexture"):
						control_node = buttons.get_child(button_node).get_node("SmallTexture")
						control_node.visible = false
					if buttons.get_child(button_node).has_node("LargeTexture"):
						control_node = buttons.get_child(button_node).get_node("LargeTexture")
						control_node.self_modulate = Color("000000")
						control_node.visible = true
					button.scale = Vector2(1.5, 1.5)
				else:
					if buttons.get_child(button_node).has_node("SmallColorRect"):
						control_node = buttons.get_child(button_node).get_node("SmallColorRect")
						control_node.scale = Vector2(1, 1)
					if buttons.get_child(button_node).has_node("LargeColorRect"):
						control_node = buttons.get_child(button_node).get_node("LargeColorRect")
						control_node.color = Color("7f7f7f")
						control_node.scale = Vector2(1, 1)
					if buttons.get_child(button_node).has_node("SmallTexture"):
						control_node = buttons.get_child(button_node).get_node("SmallTexture")
						control_node.self_modulate = button_colors[button_node]
						control_node.visible = true
					if buttons.get_child(button_node).has_node("LargeTexture"):
						control_node = buttons.get_child(button_node).get_node("LargeTexture")
						control_node.visible = false
					button.scale = Vector2(1, 1)


func move_object() -> void:
	if (object_info.type == "stamp" or object_info.type == "text") and mode != "move" and object_info.node:
		old_position = object_info.position
		old_mouse_position = Vector2(0.0, 0.0) if object_info.layer == null else object_info.layer.get_local_mouse_position().rotated(deg_to_rad(-layer_rotation)) * layer_scale
		select_rect.visible = false
		buttons.visible = false
		mode = "move"


func delete_object():
	if object_info.node != null:
		emit_signal("object_deleted", object_info)
	clear()
	mode = "idle"


func resize_object() -> void:
	if (object_info.type == "stamp" or object_info.type == "text") and mode != "resize" and object_info.node:
		old_scale = object_info.scale
		old_mouse_position = object_info.layer.get_local_mouse_position().rotated(deg_to_rad(-layer_rotation))
		select_rect.visible = false
		buttons.visible = false
		move_button.visible = false
		mode = "resize"


func show_object_settings():
	if object_info.settings != null and settings_popup_script != null:
		var screen_center_position = Vector2(0.0, 0.0) if get_viewport() == null or get_viewport().get_camera_2d() else get_viewport().get_camera_2d().get_screen_center_position()
		var viewport_position = Vector2(0.0, 0.0) if object_info.layer == null or object_info.layer.get_viewport() == null or object_info.layer.get_viewport().get_parent() is not SubViewportContainer else object_info.layer.get_viewport().get_parent().global_position
		var settings_button = buttons.get_node_or_null("SettingsButton")
		var test = settings_button.global_position
		settings_popup_init_params["popup_global_position"] = ((positioner.global_position + settings_button.position) - viewport_position) + Vector2(10.0 if settings_button == null else settings_button.size.x + 10.0, 0.0)
		PopupManager.add_custom_popup(settings_popup_script, settings_popup_init_params, get_parent().get_parent())


func edit_object_text():
	if object_info.node != null and object_info.type == "text" and object_info.text != null:
		select_rect.visible = false
		object_info.node.visible = false
		move_button.visible = false
		edit_text.set("theme_override_font_sizes/font_size", object_info.node.text_font_size)
		edit_text.set("theme_override_fonts/font", FontManager.get_font(object_info.node.text_font))
		edit_text.text = object_info.text
		edit_text_color_rect.visible = true
		edit_text_rect.visible = true
		edit_text.visible = true
		edit_text.grab_focus()
		mode = "text"


func _change_object_text(new_text: String):
	if object_info.node != null and object_info.type == "text" and object_info.text != null and "text_box" in object_info.node:
		object_info.text = new_text
		emit_signal("object_text_edited", object_info)
		object_info.node.visible = true
		reset_object_info()
		mode = "idle"


func _change_object_settings(new_settings: Variant):
	object_info.settings = new_settings
	if object_info.node != null:
		emit_signal("object_settings_changed", object_info)
		if object_info.position != object_info.node.position:
			object_info.position = object_info.node.position
		if object_info.rotation != object_info.node.rotation:
			object_info.rotation = object_info.node.rotation_degrees
		if ("size" in object_info.node and object_info.size != object_info.node.size) or ("texture" in object_info.node and object_info.size != object_info.node.texture.get_size()):
			object_info.size = object_info.node.texture.get_size() if "texture" in object_info.node else object_info.node.size
		if object_info.scale != object_info.node.scale:
			object_info.scale = object_info.node.scale


func maybe_update_object_text():
	if object_info.node != null and object_info.type == "text" and object_info.text != null and "text_box" in object_info.node:
		if edit_text.text == null or edit_text.text == "":
			delete_object()
		else:
			_change_object_text(edit_text.text)


func update_object_box():
	if mode == "move" and object_info.node != null:
		emit_signal("object_moved", object_info)
	elif mode == "resize" and object_info.node != null:
		emit_signal("object_resized", object_info)
	elif mode == "text":
		maybe_update_object_text()
	mode = "idle"
	edit_text.visible = false
	edit_text_color_rect.visible = false
	edit_text_rect.visible = false
	select_rect.visible = true
	buttons.visible = true
	scaler.scale = Vector2(layer_scale, layer_scale)
	var calculated_position = Vector2(object_info.position.x + (object_info.offset.x * object_info.scale.x), object_info.position.y + (object_info.offset.y * object_info.scale.y))
	var screen_center_position = Vector2(0.0, 0.0) if get_viewport() == null or get_viewport().get_camera_2d() == null else get_viewport().get_camera_2d().get_screen_center_position()
	var safe_depth_x = 0.0 if screen_center_position.x == 0.0 else (screen_center_position.x * layer_depth) / screen_center_position.x
	var safe_depth_y = 0.0 if screen_center_position.y == 0.0 else (screen_center_position.y * layer_depth) / screen_center_position.y
	var safe_depth_position = Vector2(screen_center_position.x - (screen_center_position.x * safe_depth_x), screen_center_position.y - (screen_center_position.y * safe_depth_y))
	positioner.position = (calculated_position + ((calculated_position - (calculated_position - safe_depth_position)) / scaler.scale)).rotated(deg_to_rad(layer_rotation))
	move_button.position = Vector2.ZERO
	positioner.rotation = deg_to_rad(object_info.rotation) + deg_to_rad(layer_rotation)
	positioner.pivot_offset = layer_anchor
	buttons.rotation = deg_to_rad(object_info.rotation) + deg_to_rad(layer_rotation)
	buttons.pivot_offset = layer_anchor
	if object_info.node:
		object_info.node.visible = true
		object_info.node.self_modulate.a = 1
	if object_info.type == "stamp" or object_info.type == "text":
		move_button.visible = true
	else:
		move_button.visible = false
	#if !check_focus():
		#close()


func close():
	clear()
	mode = "idle"


func _check_focus(focused_node: Node = null) -> bool:
	#if has_focus() or move_button.has_focus() or edit_text.has_focus():
		#return true
	#for button in buttons.get_children():
		#if button.has_focus():
			#return true
		#if button.get_child_count() > 0:
			#for button_child in buttons.get_children():
				#if button_child.has_focus():
					#return true
	#return false
	var parents = []
	var current_node = focused_node
	while current_node != null:
		parents.append(current_node)
		current_node = current_node.get_parent()
	return parents.has(self)
