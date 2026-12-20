extends Control

signal set_new_slider_value

@onready var slider_box = $SliderBox
@onready var slider = $Slider
@onready var ok_button = $OKButton
var slider_value = 10
var old_size_box_text: String = "0"
var is_int: bool = true


func _ready() -> void:
	slider_box.return_line.connect(_set_size_value)
	slider.value_changed.connect(_set_size_value)
	slider.set_value_no_signal(slider_value)
	slider_box.init("int" if is_int else "float", str(slider_value), slider.min_value, slider.max_value)
	ok_button.pressed.connect(_set_new_size_value.bind(true))


func init(init_dictionary: Dictionary):
	if "is_int" in init_dictionary and init_dictionary.is_int is bool:
		is_int = init_dictionary.is_int
		slider.rounded = is_int
	if "min_value" in init_dictionary and (init_dictionary.min_value is float or init_dictionary.min_value is int):
		slider.min_value = float(init_dictionary.min_value)
	if "max_value" in init_dictionary and (init_dictionary.max_value is float or init_dictionary.max_value is int):
		slider.max_value = float(init_dictionary.max_value)
	if "current_value" in init_dictionary and (init_dictionary.current_value is float or init_dictionary.current_value is int):
		slider.set_value_no_signal(float(init_dictionary.current_value))
		slider_value = slider.value
	slider_box.init("int" if is_int else "float", str(slider_value), slider.min_value, slider.max_value)
	slider_box._update_text(str(int(slider_value) if is_int else slider_value))


func _set_size_value(new_size: float, send_signal: bool = true, close_slider_popup: bool = false):
	slider.set_value_no_signal(new_size)
	if send_signal:
		_set_new_size_value(close_slider_popup)
	slider_value = slider.value
	slider_box._update_text(str(int(slider_value) if is_int else slider_value))


func _set_new_size_value(close_slider_popup: bool = false):
	emit_signal("set_new_slider_value", {"slider_value": slider.value if !is_int else int(slider.value), "close_slider_popup": close_slider_popup})


func set_slider_size(new_slider_size: Vector2):
	var safe_slider_size = Vector2(max(new_slider_size.x, 180.0), max(new_slider_size.y, 60.0))
	size = safe_slider_size
	slider.size = Vector2(safe_slider_size.x, 20.0)
	slider.position = Vector2(0.0, size.y - slider.size.y)
	ok_button.position = Vector2(size.x - ok_button.size.x, 0.0)
