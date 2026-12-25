extends Selector

var level_button = preload("res://engine/level/level_button.tscn")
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


func init(new_mode: String) -> void:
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
		render()
	elif mode == "block":
		load_columns = 10
		results_per_page = load_rows * load_columns
		cache_slug = "my_blocks"
		set_columns(load_columns)
		set_lister_width(600)
		set_lister_height(300)
		set_lister_h_separation(0)
		set_lister_v_separation(0)
		render()


func render() -> void:
	var saved_files_list = []
	match mode:
		"level": saved_files_list = FileManager.list_saved_files("level"); cache_slug = "my_levels"
		"block": saved_files_list = FileManager.list_saved_files("block"); cache_slug = "my_blocks"
	set_total_results(saved_files_list.size())
	set_page(get_last_remembered_page())
	set_list(saved_files_list)


func display_list(list_array: Array) -> void:
	list = list_array
	for child in list_container.get_children():
		child.queue_free()
	loading_text.visible = false
	no_results_found_text.visible = false
	if list_array.is_empty():
		no_results_found_text.visible = true
	var truncated_list = list_array.slice(results_per_page * (page - 1), results_per_page * page)
	add_load_infos(truncated_list)


func add_load_info(load_info: Dictionary) -> void:
	if mode == "level":
		var level = level_button.instantiate()
		level.send_data = false
		add_node_with_select_signal(level, "level_selected", load_info)
		level.init(load_info.folder)
	elif mode == "block":
		var block = block_button.instantiate()
		block.send_data = false
		add_node_with_select_signal(block, "block_selected", load_info)
		block.local_custom_block_init(load_info.folder)


func add_load_infos(load_array: Array) -> void:
	for load_info in load_array:
		add_load_info(load_info)
