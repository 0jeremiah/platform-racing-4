extends ButtonPopup

@onready var load_scene = preload("res://pages/editor/load/load.tscn")

var load_node = null
var load_func = null
var mode = ""
var maybe_delete_params = {}


func _ready() -> void:
	super()
	load_node = load_scene.instantiate()
	add_node_to_holder(load_node)
	create_button("Load", Callable(self, "_load"))
	create_button("Delete", Callable(self, "_maybe_delete"))
	create_button("Cancel", Callable(self, "_cancel"))


func init(init_params: Dictionary):
	if "mode" in init_params:
		mode = init_params.mode
		load_node.init(mode)
	if "load_func" in init_params:
		load_func = init_params.load_func


func _load():
	if load_func != null:
		var load_params = load_node.get_load_params()
		if load_params.title != "" and load_func is Callable:
			load_func.call(load_params.folder, load_params.title, load_params.comment)
			queue_free()


func _maybe_delete():
	maybe_delete_params = load_node.get_load_params()
	PopupManager.add_confirm_popup(Callable(self, "_confirm_delete"), "Are you sure you want to delete '" + maybe_delete_params.title + "'?\nOnce you delete this, it can never be brought back.", self)


func _confirm_delete():
	FileManager.delete_folder(mode, maybe_delete_params.folder)
	load_node.render()
	maybe_delete_params = {}


func _cancel():
	queue_free()
