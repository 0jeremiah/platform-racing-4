extends ButtonPopup

var text_settings = preload("res://pages/editor/setting_popups/text_settings/text_settings.tscn")

var text_settings_node = null
var text_settings_func = null


func _ready() -> void:
	super()
	set_intrusive(false)
	set_auto_position(false)
	set_die_without_focus(true)
	text_settings_node = text_settings.instantiate()
	text_settings_node.parent = self
	add_node_to_holder(text_settings_node)
	text_settings_node.text_settings_changed.connect(_text_settings_changed)
	create_button("OK", Callable(self, "_ok"))


func init(init_params: Dictionary):
	if "text_settings_func" in init_params:
		text_settings_func = init_params.text_settings_func
	if "text_node" in init_params:
		var settings = {"text_font": init_params.text_node.text_font,
		"text_font_size": init_params.text_node.text_font_size,
		"text_position": init_params.text_node.text_position, "text_scale": init_params.text_node.text_scale,
		"text_rotation": init_params.text_node.text_rotation, "text_color": init_params.text_node.text_color}
		text_settings_node.set_settings(settings)
	if "popup_global_position" in init_params:
		set_popup_global_position(init_params.popup_global_position)


func _text_settings_changed(text_data: Dictionary):
	if text_settings_func:
		text_settings_func.call(text_data)


func _ok() -> void:
	queue_free()
