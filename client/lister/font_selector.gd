extends Selector
class_name FontSelector

signal font_clicked
signal font_selected

var font_button = preload("res://fonts/font_button.tscn")
var request_array: Array = []
var font_rows: int = 5
var font_columns: int = 1


func _ready() -> void:
	super()
	results_per_page = font_rows * font_columns
	cache_seconds = 60 * 60
	pagination_slug = "fontselector"
	set_columns(font_columns)
	set_lister_width(300)
	set_lister_height(200)
	set_lister_h_separation(0)
	set_lister_v_separation(0)
	pagination.init(1, 0, 6, false)
	pagination.update_display()
	show_fonts()


func display_list(list_array: Array):
	list = list_array
	for child in list_container.get_children():
		child.queue_free()
	loading_text.visible = false
	no_results_found_text.visible = false
	if list_array.is_empty():
		no_results_found_text.visible = true
	var truncated_list = list_array.slice(results_per_page * (page - 1), results_per_page * page)
	add_fonts(truncated_list)


func show_fonts():
	var font_list = []
	for font_key in FontManager.font_list.keys():
		font_list.append({"id": font_key})
	set_total_results(font_list.size())
	set_page(get_last_remembered_page())
	set_list(font_list)


func add_font(font_info: Dictionary):
	var new_font_button = font_button.instantiate()
	new_font_button.font_clicked.connect(click_font)
	new_font_button.font_selected.connect(select_font)
	add_node(new_font_button)
	new_font_button.init(font_info.id)


func add_fonts(font_array: Array):
	for font in font_array:
		add_font(font)


func click_font(font_data: Dictionary):
	emit_signal("font_clicked", font_data)


func select_font(font_data: Dictionary):
	emit_signal("font_selected", font_data)
