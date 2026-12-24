extends Selector

signal load_info_clicked
signal load_info_selected

var level_row = preload("res://pages/editor/load/level_row.tscn")
var block_button = preload("res://blocks/block_button.tscn")
var selected_folder = ""
var selected_title = ""
var selected_comment = ""
var mode = "level"
var load_rows: int = 10
var load_columns: int = 1


func _ready() -> void:
	super()
	results_per_page = load_rows * load_columns
	cache_slug = ""
	cache_seconds = 60 * 60
	set_columns(10)
	set_lister_width(512)
	set_lister_height(518)
	set_lister_h_separation(0)
	set_lister_v_separation(0)
	pagination.init(1, 0, 6, false)
	pagination.update_display()


func init(new_mode: String):
	mode = new_mode
	if mode == "level":
		load_columns = 1
		results_per_page = load_rows * load_columns
		cache_slug = "my_levels"
		set_columns(load_columns)
		set_lister_width(500)
		set_lister_height(500)
		set_lister_h_separation(0)
		set_lister_v_separation(0)
		var level_list = FileManager.list_saved_files("level")
		set_total_results(level_list.size())
		set_page(get_last_remembered_page())
		set_list(level_list)
	elif mode == "block":
		load_columns = 10
		results_per_page = load_rows * load_columns
		cache_slug = "my_blocks"
		set_columns(load_columns)
		set_lister_width(600)
		set_lister_height(300)
		set_lister_h_separation(0)
		set_lister_v_separation(0)
		var block_list = FileManager.list_saved_files("block")
		set_total_results(block_list.size())
		set_page(get_last_remembered_page())
		set_list(block_list)


func display_list(list_array: Array):
	list = list_array
	for child in list_container.get_children():
		child.queue_free()
	loading_text.visible = false
	no_results_found_text.visible = false
	if list_array.is_empty():
		no_results_found_text.visible = true
	var truncated_list = list_array.slice(results_per_page * (page - 1), results_per_page * page)
	add_load_infos(truncated_list)


func add_load_info(load_info: Dictionary):
	if mode == "level":
		var row = level_row.instantiate()
		row.get_node("LevelLabel").text = load_info.title
		if load_info.comment != "":
			row.get_node("DescriptionLabel").text = load_info.comment
		else:
			row.get_node("DescriptionLabel").text = ""
		add_node(row)
		var button = row.get_node("Button")
		button.button_down.connect(click_load_info.bind(load_info))
		button.pressed.connect(select_load_info.bind(load_info))
	elif mode == "block":
		pass
		var block = block_button.instantiate()
		#var block_title = save_info.title
		#var block_comment = save_info.comment
		#new_block_button.tooltip_text = save_info.title + "\n" + save_info.comment
		var block_data = FileManager.load_from_folder("block", load_info.folder)
		if block_data:
			var texture = ImageTexture.create_from_image(BlockManager._load_custom_block_image(block_data.custom_image))
			add_node(block)
			block.set_block_texture(texture)
			block.block_selected.connect(select_load_info.bind(load_info))


func add_load_infos(load_array: Array):
	for load_info in load_array:
		add_load_info(load_info)


func click_load_info(load_info_data: Dictionary):
	emit_signal("load_info_clicked", load_info_data)


func select_load_info(load_info_data: Dictionary):
	emit_signal("load_info_selected", load_info_data)
