class_name DefaultState extends State

func Enter():
	#print(character.get_type_string() + " Entered Default")
	# TODO: Default Should be bouncing up and down in spawn. Should set collision for enemy spawn rocks.
	# These are technically cleanup for the respawn state, probably can be removed
	# Alternatively could be preserved for safety
	character.default_color()
	character.set_collision_layer_value(4, true)
	character.set_collision_mask_value(3, true)
	character.speed_mod = 0
	if character.in_spawn:
		_nav_spawn_exit()
	
	
			
func Exit():
	#print(character.get_type_string() + " Exited Default")
	pass
	
func _nav_spawn_exit() -> void:
	character.navigation_agent_2d.target_position = GameManager.SpawnMarker
	

func Physics_Update(_delta) -> void:
	if character.navigation_agent_2d.is_navigation_finished():
		character.in_spawn = false
	if not character.in_spawn:
		match character.enemy_type:
			character.EnemyTypes.Follow:
				state_machine.change_state("chase", "From Set Active")
			character.EnemyTypes.Ambush:
				state_machine.change_state("chase", "From Set Active")
			character.EnemyTypes.Random:
				state_machine.change_state("wander", "From Set Active")
			character.EnemyTypes.Patrol:
				state_machine.change_state("wander", "From Set Active")
	
