extends ButtonPopup

@onready var save = preload("res://pages/editor/save/save.tscn")

var save_node = null
var save_func = null
var mode = ""


func _ready() -> void:
	super()
	save_node = save.instantiate()
	add_node_to_holder(save_node)
	create_button("Save", Callable(self, "_save"))
	create_button("Cancel", Callable(self, "_cancel"))


func init(init_params: Dictionary):
	if "mode" in init_params:
		mode = init_params.mode
	if "save_func" in init_params:
		save_func = init_params.save_func
	if mode != "":
		save_node.init(mode)


func _save():
	if save_func != null:
		var save_params = save_node.get_save_title_and_comment()
		if save_params.title != "":
			save_func.call(save_params.title, save_params.comment)
			queue_free()
		else:
			PopupManager.add_message_popup("I'm not sure what would happen if you didn't enter a title, but it would probably destroy the world.", self)


func _cancel():
	queue_free()
