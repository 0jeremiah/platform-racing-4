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
	hit_blocks()
	animations.play("slash")


func hit_blocks():
	var bodies = sword_area.get_overlapping_bodies()
	for body in bodies:
		if body is BlockScene:
			var coords = body.get_coods()
			var tile_map_layer = body.tile_map_layer
			var body_global = global_position
			var tile_position = tile_map_layer.map_to_local(tile_map_layer.local_to_map(tile_map_layer.to_local(body_global)))
			var tile_global = tile_map_layer.to_global(tile_position)
			var direction = (body_global - tile_global).normalized()
			var events = get_tile_map_layer_events(direction)
			touch_block(tile_map_layer, coords, events, direction)


func hit_player(_character: Character) -> void:
	_character.movement.current_velocity += Vector2(-3500.0 * (max_scale_strength * (1 - (life / old_life))), -3300.0)
	_character.movement.hitstun(_character, 2.5, 20)
