extends ProjectileEffect

@onready var rocket_area = $RocketArea


func _ready() -> void:
	set_projectile_area(rocket_area)


func hit_player(_character: Character) -> void:
	_character.velocity += Vector2(-500.0, -100.0)
	_character.movement.hitstun(_character, 2.5, 20)


func hit_block(tile_map_layer: ConfigurableTileMapLayer, coords: Vector2i, events: Array, normal: Vector2 = Vector2.ZERO) -> void:
	var block_info = tile_map_layer.get_block(coords)
	if block_info.id != "" and block_info.settings != null and block_info.settings.active:
		var still_existing_events = events
		for event in events:
			var side = block_info.settings.get(event)
			if side and side.type == ConfigurableBlockSideSettings.MINE:
				TileEffects.explode(tile_map_layer, coords, 4)
				if block_info.settings != null:
					still_existing_events.erase(event)
				else:
					return
			if side and (side.type == ConfigurableBlockSideSettings.SHATTER or side.type == ConfigurableBlockSideSettings.CRUMBLE):
				TileEffects.shatter(tile_map_layer, coords, 10, true)
				return
		TileEffects.explode(tile_map_layer, coords, 4)
		if tile_map_layer.get_block(coords).settings != null and !still_existing_events.is_empty():
			touch_block(tile_map_layer, coords, still_existing_events, normal)
		queue_free()
