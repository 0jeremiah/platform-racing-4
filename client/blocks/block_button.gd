extends Control

signal block_clicked
signal block_selected

@onready var block_button = $BlockButton
@onready var teleport_block = $BlockButton/TeleportBlock
var id: String = ""
var settings: Dictionary = {}
var folder = ""
var data = {}
var block_size: float = 48.0
var send_data: bool = true


func _ready() -> void:
	block_button.button_down.connect(click_block)
	block_button.pressed.connect(select_block)


func init(block_id: String, block_settings: Dictionary):
	if block_id in BlockManager._blocks:
		id = block_id
		settings = block_settings
		teleport_block.visible = false
		block_button.texture_normal = BlockManager.get_block_texture(id)
		var block_instance = ConfigurableBlockSettings.new()
		block_instance.import_settings(settings)
		if block_instance.has_side_type(ConfigurableBlockSideSettings.TELEPORT):
			teleport_block.visible = true
			teleport_block.texture = BlockManager.get_block_teleport_texture(id)
			teleport_block.self_modulate = block_instance.settings.teleport_color
		block_button.tooltip_text = block_instance.title + "\n" + block_instance.comment
		data = {"id": id, "settings": settings}


func local_custom_block_init(block_folder: String):
	folder = block_folder
	var block_data = FileManager.load_from_folder("block", folder)
	if !block_data.is_empty():
		block_button.texture_normal = ImageTexture.create_from_image(BlockManager._load_custom_block_image(block_data.custom_image))
		var title = block_data.get("title", "")
		var comment = block_data.get("comment", "")
		block_button.tooltip_text = title + "\n" + comment
		data = {"folder": folder, "title": title, "comment": comment}


func click_block():
	if !data.is_empty():
		if send_data:
			emit_signal("block_clicked", data)
		else:
			emit_signal("block_clicked")


func select_block():
	if !data.is_empty():
		if send_data:
			emit_signal("block_selected", data)
		else:
			emit_signal("block_selected")


func _process(_delta: float) -> void:
	custom_minimum_size = Vector2(block_size * 1.25, block_size * 1.25)
	block_button.size = Vector2(block_size, block_size)
	block_button.pivot_offset = Vector2(block_button.size.x / 2, block_button.size.y / 2)
	size = Vector2(block_size * 1.25, block_size * 1.25)
	block_button.position = Vector2((size.x - block_button.size.x) / 2, (size.y - block_button.size.y) / 2)
	if block_button.visible and block_button.is_hovered():
		if block_button.is_pressed():
			block_button.scale = Vector2(1, 1)
			block_button.self_modulate = Color(0.75, 0.75, 0.75)
		else:
			block_button.scale = Vector2(1.25, 1.25)
			block_button.self_modulate = Color(1.25, 1.25, 1.25)
	else:
		block_button.scale = Vector2(1, 1)
		block_button.self_modulate = Color(1, 1, 1)
