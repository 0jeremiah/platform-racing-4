extends ButtonPopup

@onready var load_scene = preload("res://pages/editor/load/load.tscn")

var load_node = null
var load_func = null
var mode = ""


func _ready() -> void:
	super()
	load_node = load_scene.instantiate()
	add_node_to_holder(load_node)
	create_button("Load", Callable(self, "_load"))
	create_button("Delete", Callable(self, "_maybe_delete"))
	create_button("Cancel", Callable(self, "_cancel"))


func init(init_params: Dictionary) -> void:
	if "mode" in init_params:
		mode = init_params.mode
		load_node.init(mode)
	if "load_func" in init_params:
		load_func = init_params.load_func


func _load() -> void:
	if load_func != null:
		var load_data = load_node.get_selected_data()
		if load_data is Dictionary and load_data.has("folder") and load_data.has("title") and load_data.title != "" and load_func is Callable:
			load_func.call(load_data.folder, load_data.title, load_data.get("comment", ""))
			queue_free()


func _maybe_delete() -> void:
	var load_data = load_node.get_selected_data()
	if load_data is Dictionary and load_data.has("folder"):
		var save_data = FileManager.load_from_folder(mode, load_data.folder)
		var title = save_data.get("title", "")
		PopupManager.add_confirm_popup(Callable(self, "_confirm_delete"), "Are you sure you want to delete this " + mode + "?\n\n'" + title + "'\n\nOnce you delete this, it can never be brought back.", self)


func _confirm_delete() -> void:
	var load_data = load_node.get_selected_data()
	if load_data is Dictionary and load_data.has("folder"):
		FileManager.delete_folder(mode, load_data.folder)
		match mode:
			"level": ListCache.delete_cache("my_levels")
			"block": ListCache.delete_cache("my_blocks")
		load_node.render()


func _cancel() -> void:
	queue_free()
