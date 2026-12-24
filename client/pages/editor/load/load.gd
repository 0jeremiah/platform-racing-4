extends Control

const LEVEL_ROW = preload("res://pages/editor/load/level_row.tscn")
const BLOCK_BUTTON = preload("res://blocks/block_button.tscn")
var selected_folder = ""
var selected_title = ""
var selected_comment = ""

var mode = ""

@onready var load_label = $LoadLabel
@onready var load_lister = $LoadLister


func _ready() -> void:
	load_lister.load_info_clicked.connect(_click_load_info)
	load_lister.load_info_selected.connect(_select_load_info)
	load_lister.resized.connect(_change_size)


func init(new_mode: String):
	mode = new_mode
	load_lister.init(mode)
	match mode:
		"level": load_label.text = "-- Load Level --"
		"block": load_label.text = "-- Load Block --"
		_: load_label.text = "-- Load --"


func _change_size() -> void:
	load_label.size.x = load_lister.size.x
	size = Vector2(load_lister.size.x, load_lister.position.y + load_lister.size.y)
	load_lister.resized.disconnect(_change_size)


func get_load_params() -> Dictionary:
	return {"folder": selected_folder, "title": selected_title, "comment": selected_comment}


func _click_load_info(load_info: Dictionary) -> void:
	pass


func _select_load_info(load_info: Dictionary) -> void:
	selected_folder = load_info.folder
	selected_title = load_info.title
	selected_comment = load_info.comment
