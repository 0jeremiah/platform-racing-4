extends Control

signal text_settings_changed

@onready var font_picker_popup = preload("res://pages/editor/setting_popups/font_picker/font_picker_popup.gd")
@onready var text_font_button = $TextFontButton
@onready var text_font_size_box = $TextFontSizeBox
@onready var text_position_x_box = $TextPositionXBox
@onready var text_position_y_box = $TextPositionYBox
@onready var text_scale_x_box = $TextScaleXBox
@onready var text_scale_y_box = $TextScaleYBox
@onready var text_rotation_box = $TextRotationBox
@onready var text_color_button = $TextColorButton

var text_font: String = "actionman"
var text_font_size: int = 28
var text_position: Vector2 = Vector2(0.0, 0.0)
var text_scale: Vector2 = Vector2(1.0, 1.0)
var text_rotation: float = 0.0
var text_color: Color = Color("071E6B")
var parent = null


func _ready() -> void:
	if text_font in FontManager.font_list:
		text_font_button.set("theme_override_fonts/font", FontManager.get_font(text_font))
		text_font_button.text = FontManager.font_list[text_font].title
	text_font_button.pressed.connect(_show_font_picker_popup)
	text_font_size_box.init("int", str(text_font_size), 1, 2000)
	text_font_size_box.return_line.connect(_update_text_font_size)
	text_position_x_box.init("float", str(text_position.x), -9999999999999999999999999999999999999999.9999999999999999, 9999999999999999999999999999999999999999.9999999999999999)
	text_position_x_box.return_line.connect(_update_text_position_x)
	text_position_y_box.init("float", str(text_position.y), -9999999999999999999999999999999999999999.9999999999999999, 9999999999999999999999999999999999999999.9999999999999999)
	text_position_y_box.return_line.connect(_update_text_position_y)
	text_scale_x_box.init("float", str(text_scale.x), -9999999999999999.9999999999999999, 9999999999999999.9999999999999999)
	text_scale_x_box.return_line.connect(_update_text_scale_x)
	text_scale_y_box.init("float", str(text_scale.y), -9999999999999999.9999999999999999, 9999999999999999.9999999999999999)
	text_scale_y_box.return_line.connect(_update_text_scale_y)
	text_rotation_box.init("float", str(text_rotation), -359.9999999999999999, 359.9999999999999999)
	text_rotation_box.return_line.connect(_update_text_rotation)
	text_color_button.set_color_button_scale(Vector2(0.625, 0.625))
	text_color_button.set_color(text_color)
	text_color_button.parent = self
	text_color_button.colorbutton_color_changed.connect(_update_text_color)


func send_signal():
	emit_signal("text_settings_changed", {"text_font": text_font, "text_font_size": text_font_size,
	"text_position": {"x": text_position.x, "y": text_position.y}, "text_scale": {"x": text_scale.x, "y": text_scale.y},
	"text_rotation": text_rotation, "text_color": text_color.to_html(false)})


func _show_font_picker_popup():
	PopupManager.add_custom_popup(font_picker_popup, {"fontpicker_func": Callable(self, "_update_text_font"), "popup_global_position": Vector2(text_font_button.global_position.x + text_font_button.size.x + 10, text_font_button.global_position.y)}, self if parent == null else parent)


func _update_text_font(font_data: Dictionary):
	if font_data.has("id"):
		text_font = font_data.id
		if text_font in FontManager.font_list:
			text_font_button.set("theme_override_fonts/font", FontManager.get_font(text_font))
			text_font_button.text = FontManager.font_list[text_font].title
		send_signal()


func _update_text_font_size(new_text_font_size: int):
	text_font_size = new_text_font_size
	send_signal()


func _update_text_position_x(new_text_position_x: float):
	text_position = Vector2(new_text_position_x, text_position.y)
	send_signal()


func _update_text_position_y(new_text_position_y: float):
	text_position = Vector2(text_position.x, new_text_position_y)
	send_signal()


func _update_text_scale_x(new_text_scale_x: float):
	text_scale = Vector2(new_text_scale_x, text_scale.y)
	send_signal()


func _update_text_scale_y(new_text_scale_y: float):
	text_scale = Vector2(text_scale.x, new_text_scale_y)
	send_signal()


func _update_text_rotation(new_text_rotation: float):
	text_rotation = new_text_rotation
	send_signal()


func _update_text_color(new_text_color: Color):
	text_color = new_text_color
	send_signal()


func set_settings(new_settings: Dictionary):
	if new_settings.has("text_font"):
		text_font = new_settings.text_font
		if text_font in FontManager.font_list:
			text_font_button.set("theme_override_fonts/font", FontManager.get_font(text_font))
			text_font_button.text = FontManager.font_list[text_font].title
	if new_settings.has("text_font_size"):
		text_font_size = clamp(new_settings.text_font_size, 1, 2000)
		text_font_size_box._update_text(str(text_font_size))
	if new_settings.has("text_position"):
		text_position = Vector2(clamp(new_settings.text_position.x, -9999999999999999999999999999999999999999.9999999999999999, 9999999999999999999999999999999999999999.9999999999999999), clamp(new_settings.text_position.y, -9999999999999999999999999999999999999999.9999999999999999, 9999999999999999999999999999999999999999.9999999999999999))
		text_position_x_box._update_text(str(text_position.x))
		text_position_y_box._update_text(str(text_position.y))
	if new_settings.has("text_scale"):
		text_scale = Vector2(clamp(new_settings.text_scale.x, -9999999999999999.9999999999999999, 9999999999999999.9999999999999999), clamp(new_settings.text_scale.y, -9999999999999999.9999999999999999, 9999999999999999.9999999999999999))
		text_scale_x_box._update_text(str(text_scale.x))
		text_scale_y_box._update_text(str(text_scale.y))
	if new_settings.has("text_rotation"):
		text_rotation = clamp(new_settings.text_rotation, -359.9999999999999999, 359.9999999999999999)
		text_rotation_box._update_text(str(text_rotation))
	if new_settings.has("text_color"):
		text_color = Color(new_settings.text_color)
		text_color_button.set_color(text_color)
