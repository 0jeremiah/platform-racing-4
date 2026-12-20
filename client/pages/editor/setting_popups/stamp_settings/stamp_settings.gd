extends Control

signal stamp_settings_changed

@onready var stamp_picker_popup = preload("res://pages/editor/setting_popups/stamp_picker/stamp_picker_popup.gd")
@onready var stamp_button = $StampButton
@onready var stamp_position_x_box = $StampPositionXBox
@onready var stamp_position_y_box = $StampPositionYBox
@onready var stamp_scale_x_box = $StampScaleXBox
@onready var stamp_scale_y_box = $StampScaleYBox
@onready var stamp_rotation_box = $StampRotationBox

var stamp_id: String = "cactus"
var stamp_position: Vector2 = Vector2(0.0, 0.0)
var stamp_scale: Vector2 = Vector2(1.0, 1.0)
var stamp_rotation: float = 0.0
var parent = null


func _ready() -> void:
	stamp_button.send_data = false
	stamp_button.init(stamp_id)
	stamp_button.stamp_clicked.connect(_show_stamp_picker_popup)
	stamp_position_x_box.init("float", str(stamp_position.x), -9999999999999999999999999999999999999999.9999999999999999, 9999999999999999999999999999999999999999.9999999999999999)
	stamp_position_x_box.return_line.connect(_update_stamp_position_x)
	stamp_position_y_box.init("float", str(stamp_position.y), -9999999999999999999999999999999999999999.9999999999999999, 9999999999999999999999999999999999999999.9999999999999999)
	stamp_position_y_box.return_line.connect(_update_stamp_position_y)
	stamp_scale_x_box.init("float", str(stamp_scale.x), -9999999999999999.9999999999999999, 9999999999999999.9999999999999999)
	stamp_scale_x_box.return_line.connect(_update_stamp_scale_x)
	stamp_scale_y_box.init("float", str(stamp_scale.y), -9999999999999999.9999999999999999, 9999999999999999.9999999999999999)
	stamp_scale_y_box.return_line.connect(_update_stamp_scale_y)
	stamp_rotation_box.init("float", str(stamp_rotation), -359.9999999999999999, 359.9999999999999999)
	stamp_rotation_box.return_line.connect(_update_stamp_rotation)


func send_signal():
	emit_signal("stamp_settings_changed", {"stamp_id": stamp_id,
	"stamp_position": {"x": stamp_position.x, "y": stamp_position.y},
	"stamp_scale": {"x": stamp_scale.x, "y": stamp_scale.y}, "stamp_rotation": stamp_rotation})


func _show_stamp_picker_popup():
	PopupManager.add_custom_popup(stamp_picker_popup, {"stamppicker_func": Callable(self, "_update_stamp_id"), "popup_global_position": Vector2(stamp_button.global_position.x + stamp_button.size.x + 10, stamp_button.global_position.y)}, self if parent == null else parent)


func _update_stamp_id(stamp_data: Dictionary):
	stamp_id = stamp_data.id
	stamp_button.init(stamp_id)
	send_signal()


func _update_stamp_position_x(new_stamp_position_x: float):
	stamp_position = Vector2(new_stamp_position_x, stamp_position.y)
	send_signal()


func _update_stamp_position_y(new_stamp_position_y: float):
	stamp_position = Vector2(stamp_position.x, new_stamp_position_y)
	send_signal()


func _update_stamp_scale_x(new_stamp_scale_x: float):
	stamp_scale = Vector2(new_stamp_scale_x, stamp_scale.y)
	send_signal()


func _update_stamp_scale_y(new_stamp_scale_y: float):
	stamp_scale = Vector2(stamp_scale.x, new_stamp_scale_y)
	send_signal()


func _update_stamp_rotation(new_stamp_rotation: float):
	stamp_rotation = new_stamp_rotation
	send_signal()


func set_settings(new_settings: Dictionary):
	if new_settings.has("stamp_id"):
		stamp_id = new_settings.stamp_id
		stamp_button.init(stamp_id)
	if new_settings.has("stamp_position"):
		stamp_position = Vector2(clamp(new_settings.stamp_position.x, -9999999999999999999999999999999999999999.9999999999999999, 9999999999999999999999999999999999999999.9999999999999999), clamp(new_settings.stamp_position.y, -9999999999999999999999999999999999999999.9999999999999999, 9999999999999999999999999999999999999999.9999999999999999))
		stamp_position_x_box._update_text(str(stamp_position.x))
		stamp_position_y_box._update_text(str(stamp_position.y))
	if new_settings.has("stamp_scale"):
		stamp_scale = Vector2(clamp(new_settings.stamp_scale.x, -9999999999999999.9999999999999999, 9999999999999999.9999999999999999), clamp(new_settings.stamp_scale.y, -9999999999999999.9999999999999999, 9999999999999999.9999999999999999))
		stamp_scale_x_box._update_text(str(stamp_scale.x))
		stamp_scale_y_box._update_text(str(stamp_scale.y))
	if new_settings.has("stamp_rotation"):
		stamp_rotation = clamp(new_settings.stamp_rotation, -359.9999999999999999, 359.9999999999999999)
		stamp_rotation_box._update_text(str(stamp_rotation))
