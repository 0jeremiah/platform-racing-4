extends Control

var selected_folder = ""
var selected_title = ""
var selected_comment = ""

var mode = ""

@onready var load_label = $LoadLabel
@onready var load_lister = $LoadLister


func _ready() -> void:
	load_lister.resized.connect(_change_size)


func init(new_mode: String):
	mode = new_mode
	load_lister.init(mode)
	match mode:
		"level": load_label.text = "-- Load Level --"
		"block": load_label.text = "-- Load Block --"
		_: load_label.text = "-- Load --"


func render() -> void:
	load_lister.render()


func _change_size() -> void:
	load_label.size.x = load_lister.size.x
	size = Vector2(load_lister.size.x, load_lister.position.y + load_lister.size.y)
	load_lister.resized.disconnect(_change_size)


func get_selected_data() -> Variant:
	return load_lister.selected_data
