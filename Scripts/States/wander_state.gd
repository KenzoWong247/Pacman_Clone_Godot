class_name WanderState extends State
const TIMEOUT = 10

func Enter() -> void:
	#print(character.get_type_string() + " Entered Wander")
	_get_new_target()
	state_machine.start_timer(TIMEOUT, true)
	
func Exit() -> void:
	#print(character.get_type_string() + " Exited Wander")
	state_machine.timer.stop()

func Physics_Update(_delta: float) -> void:
	character.animated_sprite_2d.play("walk")
	
	if character.stuck:
		_get_new_target()
		character.stuck = false
		
	if character.navigation_agent_2d.is_navigation_finished():
		_get_new_target()
	
	var dist_to_player = character.get_player_distance()
	
	if character.enemy_type == character.EnemyTypes.Patrol:
		if dist_to_player <= character.aggro_dist * GameManager.TILESIZE:
			state_machine.change_state("chase", "Within aggro distance " + str(character.get_player_distance()/GameManager.TILESIZE))
			
		if dist_to_player <= character.attack_range * GameManager.TILESIZE:
				state_machine.change_state("attack", "Within attack distance " + str(dist_to_player/GameManager.TILESIZE))

func _get_new_target() -> void:
	var target = character.map[randi_range(0, len(character.map) - 1)]
	var target_pos = Vector2(target) * GameManager.TILESIZE + Vector2(GameManager.OFFSET_VECT + GameManager.HALFTILEVECT)
	character.navigation_agent_2d.target_position = target_pos
	state_machine.start_timer(TIMEOUT, true)


func Timeout() -> void:
	_get_new_target()
