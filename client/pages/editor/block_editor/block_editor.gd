extends Node2D
class_name BlockEditor

# very much wip. mostly copied over from LevelEditor so if some
#stuff from level editor is there or something is wrong, that
#is why.

static var current_block: Dictionary
static var current_block_name: String
static var current_block_description: String
static var block_editor: Node

@onready var load_popup = preload("res://pages/editor/load_popup.gd")
@onready var save_popup = preload("res://pages/editor/save_popup.gd")
@onready var file_picker_popup = preload("res://ui/filepicker/filepicker_popup.gd")
@onready var block_manager: BlockManager = $BlockManager
#@onready var game_client = get_node("/root/Main/GameClient")
@onready var editor_camera: Camera2D = $EditorCamera
@onready var editor_events: EditorEvents = $EditorEvents
@onready var ui = $UI
@onready var cursor = $UI/Cursor
@onready var object_box = $UI/ObjectBoxUI/ObjectBox
@onready var camera_controls = $UI/CameraControls
@onready var penciler: Node2D = $Penciler
@onready var editor_menu: Node2D = $UI/EditorMenu

var default_block: Dictionary = {
	"title": "",
	"comment": "",
	"settings": BlockManager.placeholder_block.settings,
	"custom_image": {
		"art_layers": [{
			"name": "Layer 1",
			"lines": [],
			"stamps": [],
			"texts": [],
			"rotation": 0.0,
			"alpha": 100,
			"anchor": {"x": 0.0, "y": 0.0}
		}]
		}
}


func init(data: Dictionary = {}):
	#_on_connect_editor()
	pass


func _ready():
	BlockEditor.block_editor = self
	editor_menu.set_editor_mode(self)
	#tree_exiting.connect(_on_disconnect_editor)
	Jukebox.stop_song(false)
	#game_client.connect("request_editor_load", _on_request_editor_load)

	#BlockEditor.editor_cursors = get_node("EditorCursorLayer/EditorCursors") # todo: can this be joined with UI/Cursor?
	#BlockEditor.editor_cursors.init(block_manager.block_layers)
	
	var penciler: Node2D = get_node("Penciler")
	var editor_events: EditorEvents = get_node("EditorEvents")
	var cursor: Cursor = get_node("UI/Cursor")
	var editor_menu = get_node("UI/EditorMenu")
	#var layer_panel_node = get_node("UI/LayerPanel")
	#var game_client_node = get_node("/root/Main/GameClient")
	
	editor_events.connect_to([cursor, editor_menu, block_manager.block_decoder])
	#editor_events.set_game_client(game_client)
	penciler.init(block_manager.block_layers, editor_events)
	
	cursor.init(editor_menu, block_manager.block_layers)
	editor_menu.init(block_manager.block_layers, editor_events)
	editor_menu.cursor_is_enabled.connect(_on_cursor_is_enabled.bind())
	
	camera_controls.init(editor_camera)
	
	editor_menu.control_event.connect(_on_control_event)
	# now_editing_panel.init($UI/EditorMenu, self)
	
	var block = {}
	if BlockEditor.current_block:
		block = BlockEditor.current_block
		_load_block(BlockEditor.current_block)
	else:
		block = default_block
		_load_block(block)
		#var saved_block = FileManager.load_from_file()
		#if saved_block:
			#block = saved_block
			#_load_block(saved_block)
		#else:
			#block = default_block
			#_load_block(default_block)


func _load_block(block_data: Dictionary):
	editor_menu.can_edit = false
	block_manager.decode_block(block_data)
	editor_menu.can_edit = true
	block_manager.block_layers._layers_loaded()


func _import_block(block_dir: String):
	if FileAccess.file_exists(block_dir):
		var block_file = FileAccess.open(block_dir, FileAccess.READ)
		var block_data = block_file.get_as_text()
		block_file.close()
		if is_valid_block(block_data):
			_load_block(JSON.parse_string(block_data))
		else:
			PopupManager.add_message_popup("Error loading custom block, make sure the file loaded is a PR4 block, and the file isn't broken, and try again.", ui)
	else:
		PopupManager.add_message_popup("The specified path for the block does not exist :(.\nMake sure the path exists, and it wasn't moved, and try again.", ui)


func _export_block(block_dir: String):
	pass


func is_valid_block(block_string: String) -> bool:
	var block_data = JSON.parse_string(block_string)
	if block_data != null:
		if !block_data.has("image") and block_data.has("custom_image") and block_data.custom_image.has("art_layers") and block_data.has("settings"):
			var test_settings = ConfigurableBlockSettings.new()
			return test_settings.import_settings(block_data.settings)
	return false


func _enable_editing():
	editor_menu.can_edit = true


func _on_undo_pressed():
	pass


func _on_redo_pressed():
	pass


func _on_clear_pressed():
	PopupManager.add_confirm_popup(Callable(self, "_on_confirm_clear"), "WARNING!\n\nDeleting things is like burning paper; once the paper has been burnt, the paper is gone FOREVER.\n\nAre you sure you want to do this?", ui)


func _on_confirm_clear():
	_on_block_load("", "")


func _on_level_editor_pressed():
	BlockEditor.current_block = block_manager.encode_block(editor_menu.block_options_menu.block_settings_submenu.block_settings)
	#FileManager.save_to_file(BlockEditor.current_block, current_block_name)
	await Main.set_scene(Main.LEVEL_EDITOR)


func _on_load_pressed():
	PopupManager.add_custom_popup(load_popup, {"mode": "block", "load_func": Callable(self, "_on_confirm_load")}, ui)


func _on_confirm_load(block_folder = "", block_name = "", block_comment = ""):
	_on_block_load(block_folder, block_name, block_comment)


func _on_save_pressed():
	await RenderingServer.frame_post_draw
	BlockEditor.current_block = block_manager.encode_block(editor_menu.block_options_menu.block_settings_submenu.block_settings)
	PopupManager.add_custom_popup(save_popup, {"mode": "block", "save_func": Callable(self, "_on_confirm_save")}, ui)


func _on_confirm_save(block_name: String, block_comment: String):
	if block_name != "":
		editor_menu.block_options_menu.block_settings_submenu.block_settings.title = block_name
		editor_menu.block_options_menu.block_settings_submenu.block_settings.comment = block_comment
		BlockEditor.current_block = block_manager.encode_block(editor_menu.block_options_menu.block_settings_submenu.block_settings)
		FileManager.save_to_file("block", BlockEditor.current_block, block_name, block_comment)
	else:
		PopupManager.add_message_popup("ERROR: No title was given. Please enter a title and try again.", ui)


func _on_import_pressed():
	PopupManager.add_custom_popup(file_picker_popup, {"mode": "load_file", "load_func": Callable(self, "_import_block"), "extensions_list": ["json"], "title": "-- Import Block --"}, ui)


func _on_export_pressed():
	PopupManager.add_custom_popup(file_picker_popup, {"mode": "save_file", "save_func": Callable(self, "_export_block"), "title": "-- Export Block --"}, ui)


func _on_back_pressed():
	BlockEditor.current_block = block_manager.encode_block(editor_menu.block_options_menu.block_settings_submenu.block_settings)
	#FileManager.save_to_file(BlockEditor.current_block, current_block_name)
	await Main.set_scene(Main.TITLE)


func _on_block_load(block_folder = "", block_name = "", block_comment = ""):
	editor_menu.disable_editing()
	FileManager.set_current_folder("block", block_folder)
	FileManager.set_current_name("block", block_name)
	FileManager.set_current_comment("block", block_comment)
	block_manager.clear()
	var selected_block = default_block
	if (block_folder != ""):
		var loaded_block = FileManager.load_from_folder("block", block_folder)
		if !loaded_block.is_empty():
			selected_block = loaded_block
	BlockEditor.current_block = selected_block
	await get_tree().create_timer(0.1).timeout
	_load_block(selected_block)


func _on_control_event(event: Dictionary) -> void:
	pass


func _on_cursor_is_enabled(new_bool: bool) -> void:
	if new_bool:
		cursor.activate()
	else:
		cursor.deactivate()
	pass
