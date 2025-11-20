class_name IdleState extends State

func Enter():
	#print(character.get_type_string() + " Entered Idle")
	character.default_color()
	character.set_collision_mask_value(2, true)
	character.speed_mod = 0
	state_machine.start_timer(character.start_delay)
	
			
func Exit():
	#print(character.get_type_string() + " Exited Idle")
	character.set_collision_mask_value(2, false)
	state_machine.timer.stop()
	character.movement_disabled = false

func Physics_Update(_delta: float) -> void:
	character.animated_sprite_2d.play("walk")
	
func Timeout() -> void:
	state_machine.change_state("default", "Idle Timeout")
