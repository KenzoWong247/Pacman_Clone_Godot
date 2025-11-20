class_name AttackState extends State

const TIMEOUT = 0.5

func Enter() -> void:
	#print(character.get_type_string() + " Entered Attack")
	state_machine.start_timer(TIMEOUT, true)
	
func Exit() -> void:
	#print(character.get_type_string() + " Exited Attack")
	state_machine.timer.stop()
	
func Physics_Update(_delta: float) -> void:
	if character.get_player_distance() > (character.attack_range + 1) * GameManager.TILESIZE:
		state_machine.change_state("default", "Outside of attack range")
	
func Timeout() -> void:
	var move_direction = character.get_player_direction().normalized() * GameManager.HALFTILE
	character.navigation_agent_2d.target_position = player.global_position + move_direction
