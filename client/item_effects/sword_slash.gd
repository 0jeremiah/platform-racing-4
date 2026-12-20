extends ProjectileEffect

@onready var sword_area = $SwordArea
@onready var sword_hitbox = $SwordArea/SwordHitbox
@onready var animations: AnimationPlayer = $Animations
var old_life: float = GameConfig.get_value("items-effects", "sword_slash_lifetime")
var hit_space: float = 124.8 # pr3 sword slash's hitspace times pr4's block size divided by pr3's block size
# 39.0 * (128.0 / 40.0) 
var max_scale_strength: float = 1.302784893625749 # in pr3 sword slash's hitvelx is actually scaled by slash's
# graphic, which gets ever so slightly bigger ()


func _ready():
	set_projectile_area(sword_area)
	old_life = 1.0 if life <= 0.0 else life
	#get_tree().process_frame.connect(Callable(self, "hit_blocks"), CONNECT_ONE_SHOT)
	hit_blocks()
	animations.play("slash")


func hit_blocks():
	var hitbox_height = sword_hitbox.shape.size.y / 2
	var hit_points = PackedVector2Array([Vector2(hit_space, hitbox_height), Vector2(hit_space, -hitbox_height),
	Vector2(hit_space * 2, hitbox_height), Vector2(hit_space * 2, -hitbox_height), Vector2(hit_space * 3, hitbox_height),
	Vector2(hit_space * 3, -hitbox_height)])
	var bodies = sword_area.get_overlapping_bodies()
	var depth = Helpers.get_depth(self)
	var tile_map_layers = []
	for map_layer in Game.game.level_manager.level_layers.map_layers.get_children():
		if map_layer.z_axis == depth:
			tile_map_layers.append(map_layer.tile_map_layer)
			for non_static_tile_map_layer in map_layer.non_static_tile_map_layers.get_children():
				tile_map_layers.append(non_static_tile_map_layer)
	for tile_map_layer in tile_map_layers:
		for hit_point in hit_points:
			var coords = tile_map_layer.get_block_position_at_local_position(position + hit_point)
			var body_global = global_position
			var tile_position = tile_map_layer.map_to_local(tile_map_layer.local_to_map(tile_map_layer.to_local(body_global)))
			var tile_global = tile_map_layer.to_global(tile_position)
			var direction = (body_global - tile_global).normalized()
			var events = get_tile_map_layer_events(direction)
			touch_block(tile_map_layer, coords, events, direction)
	#for hit_point in hit_points:
	#for body in bodies:
		#if body is BlockScene and body.active:
			#var coords = body.get_coords()
			#var tile_map_layer = body.tile_map_layer
			#var body_global = global_position
			#var tile_position = tile_map_layer.map_to_local(tile_map_layer.local_to_map(tile_map_layer.to_local(body_global)))
			#var tile_global = tile_map_layer.to_global(tile_position)
			#var direction = (body_global - tile_global).normalized()
			#var events = get_tile_map_layer_events(direction)
			#touch_block(tile_map_layer, coords, events, direction)


func hit_player(_character: Character) -> void:
	_character.movement.current_velocity += Vector2(-3500.0 * (max_scale_strength * (1 - (life / old_life))), -3300.0)
	_character.movement.hitstun(_character, 2.5, 20)
