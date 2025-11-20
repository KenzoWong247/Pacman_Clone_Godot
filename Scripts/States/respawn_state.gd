class_name RespawnState extends State

const TIMEOUT = 1
const SPEED_MOD = 15

func Enter() -> void:
	#print(character.get_type_string() + " Entered Respawn")
	character.respawn_color()
	character.navigation_agent_2d.target_position = character.start_pos
	character.set_collision_layer_value(4, false)
	character.set_collision_mask_value(3, false)
	character.speed_mod = SPEED_MOD
	state_machine.start_timer(TIMEOUT, true)
	
func Exit() -> void:
	#print(character.get_type_string() + " Exited Respawn")
	character.default_color()
	character.set_collision_layer_value(4, true)
	character.set_collision_mask_value(3, true)
	character.speed_mod = 0
	state_machine.timer.stop()
	
func Physics_Update(_delta: float) -> void:
	character.animated_sprite_2d.play("dead")
	if character.navigation_agent_2d.is_navigation_finished():
		state_machine.change_state("default", "Reached Respawn Point")


func Timeout() -> void:
	character.navigation_agent_2d.target_position = character.start_pos
