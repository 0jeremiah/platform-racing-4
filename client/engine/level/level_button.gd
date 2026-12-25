extends Control

signal level_clicked
signal level_selected

@onready var title_label = $TitleLabel
@onready var comment_label = $CommentLabel
@onready var level_button = $LevelButton
var folder = ""
var data = {}
var send_data: bool = true


func _ready() -> void:
	level_button.button_down.connect(click_level)
	level_button.pressed.connect(select_level)


func init(level_folder: String):
	folder = level_folder
	var level_data = FileManager.load_from_folder("level", folder)
	if !level_data.is_empty():
		var title = level_data.get("title", "")
		var comment = level_data.get("comment", "")
		title_label.text = title
		comment_label.text = comment
		level_button.tooltip_text = comment
		data = {"folder": folder, "title": title, "comment": comment}


func click_level():
	if !data.is_empty():
		if send_data:
			emit_signal("level_clicked", data)
		else:
			emit_signal("level_clicked")


func select_level():
	if !data.is_empty():
		if send_data:
			emit_signal("level_selected", data)
		else:
			emit_signal("level_selected")
