class_name FleeState extends State

func Enter() -> void:
	#print(character.get_type_string() + " Entered Flee")
	character.flee_color()
	character.speed_mod = -30
	_set_flee_target()
	
func Exit() -> void:
	#print(character.get_type_string() + " Exited Flee")
	character.flee_warning = false
	character.speed_mod = 0

func Physics_Update(_delta: float) -> void:
	if character.flee_warning:
		character.animated_sprite_2d.play("flee_warning")
	else:
		character.animated_sprite_2d.play("flee")
	if character.navigation_agent_2d.is_navigation_finished():
		_set_flee_target()

func _sort_closest(a, b) -> bool:
	var player_coords = Vector2(player.get_coord_pos()[0], player.get_coord_pos()[1])
	if a.distance_to(player_coords) < b.distance_to(player_coords):
		return true
	return false

func _set_flee_target() -> void:
	var target_tiles = character.flee_tiles
	target_tiles.sort_custom(_sort_closest)
	
	var target = randi_range(1, len(target_tiles) - 1)
	
	var target_pos = Vector2(target_tiles[target]) * GameManager.TILESIZE + Vector2(GameManager.HALFTILEVECT)

	character.navigation_agent_2d.target_position = target_pos
