extends ButtonPopup

var stamp_settings = preload("res://pages/editor/setting_popups/stamp_settings/stamp_settings.tscn")

var stamp_settings_node = null
var stamp_settings_func = null


func _ready() -> void:
	super()
	set_intrusive(false)
	set_auto_position(false)
	set_die_without_focus(true)
	stamp_settings_node = stamp_settings.instantiate()
	stamp_settings_node.parent = self
	add_node_to_holder(stamp_settings_node)
	stamp_settings_node.stamp_settings_changed.connect(_stamp_settings_changed)
	create_button("OK", Callable(self, "_ok"))


func init(init_params: Dictionary):
	if "stamp_settings_func" in init_params:
		stamp_settings_func = init_params.stamp_settings_func
	if "stamp_node" in init_params:
		var settings = {"stamp_id": init_params.stamp_node.stamp_id,
		"stamp_position": init_params.stamp_node.stamp_position, "stamp_scale": init_params.stamp_node.stamp_scale,
		"stamp_rotation": init_params.stamp_node.stamp_rotation}
		stamp_settings_node.set_settings(settings)
	if "popup_global_position" in init_params:
		set_popup_global_position(init_params.popup_global_position)


func _stamp_settings_changed(stamp_data: Dictionary):
	if stamp_settings_func:
		stamp_settings_func.call(stamp_data)


func _ok() -> void:
	queue_free()
