extends ProjectileEffect

@onready var laser_bullet_area = $LaserBulletArea
var hit_strength: int = 1


func _ready() -> void:
	set_projectile_area(laser_bullet_area)


func hit_player(_character: Character) -> void:
	_character.movement.current_velocity += Vector2(-2500, 0.1)
	_character.movement.hitstun(_character, 2.5, 20)
	Jukebox.play_sound("laserhit")
	queue_free()


func hit_block(tile_map_layer: ConfigurableTileMapLayer, coords: Vector2i, events: Array, normal: Vector2 = Vector2.ZERO) -> void:
	var block_info = tile_map_layer.get_block(coords)
	if block_info.id != "" and block_info.node != null and block_info.node.active:
		touch_block(tile_map_layer, coords, events, normal)
		queue_free()
