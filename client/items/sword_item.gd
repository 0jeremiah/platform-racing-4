extends Item
class_name SwordItem

@onready var sword_slash = load("res://item_effects/sword_slash.tscn")
@onready var animations: AnimationPlayer = $Animations
var animation_timer = Timer.new()


func _ready():
	animation_timer.connect("timeout", _play_idle_animation)
	animation_timer.process_callback = 0
	animation_timer.one_shot = true


func _init_item(_character: Character):
	_character.item_manager.uses = GameConfig.get_value("items-uses", "uses_sword")


func _play_idle_animation():
	animations.play("idle")


func activate_item(_character: Character):
	if !_character.item_manager.using:
		_character.item_manager.using = true
		animations.stop()
		animations.play("swing")
		animation_timer.start(animations.get_current_animation_length())
		_character.item_manager.reload_timer = GameConfig.get_value("items-uses", "reload_sword")
		swing(_character)
		_character.movement.current_velocity += Vector2(1000.0 * _character.movement.facing, 0.0).rotated(_character.rotation)
		_character.item_manager.uses -= 1


func swing(_character: Character):
	var layer = Game.get_target_map_layer_node()
	var slash = sword_slash.instantiate()
	slash.position = _character.item_manager.determine_item_position_relative_to_character(position)
	slash.rotation = _character.rotation
	slash.set_projectile(slash, GameConfig.get_value("items-effects", "sword_slash_lifetime"), Vector2(GameConfig.get_value("items-effects", "sword_slash_speed"), 0.0), _character.movement.facing == -1, _character)
	layer.projectiles.add_child(slash)
	Jukebox.play_sound("swish")


func _remove_item(_character: Character):
	animation_timer.stop()
	_play_idle_animation()
