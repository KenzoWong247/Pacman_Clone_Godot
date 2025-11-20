class_name ChaseState extends State
const TIMEOUT = 1
const AMBUSH_TIMEOUT = 5

func Enter() -> void:
	#print(character.get_type_string() + " Entered Chase")
	var timeout = AMBUSH_TIMEOUT if character.enemy_type == character.EnemyTypes.Ambush else TIMEOUT
	state_machine.start_timer(timeout, true)
	_new_target()
	
func Exit() -> void:
	#print(character.get_type_string() + " Exited Chase")
	state_machine.timer.stop()
	
func Physics_Update(_delta: float) -> void:
	character.animated_sprite_2d.play("walk")
	var dist_to_player = character.get_player_distance()
	if character.enemy_type == character.EnemyTypes.Patrol:
		if  dist_to_player > (character.aggro_dist + 1) * GameManager.TILESIZE:
			state_machine.change_state("wander", "Outside of aggro " + str(dist_to_player/GameManager.TILESIZE))
	
	if dist_to_player <= character.attack_range * GameManager.TILESIZE + GameManager.HALFTILE:
			state_machine.change_state("attack", "Within attack distance " + str(dist_to_player/GameManager.TILESIZE))
		
	if character.nav_finished():
		_new_target()
		
func _new_target():
	var player_vel = player.velocity.normalized()
	var target_pos = player.global_position
			
			
	# TODO: Make new state to converge if within range 5
	# TODO: Maybe add randomization to targeting
	# 64 is two squares in front, but will detect through walls
	# 47 is Smallest pixel number where pathing wont go through
	
	var offset = GameManager.HALFTILE
	if character.enemy_type == GameManager.EnemyTypes.Ambush and character.get_player_distance() > 3:
		# Aim two tiles in front
		offset += GameManager.TILESIZE * 2
		
	if abs(player_vel.x) > abs(player_vel.y):
		target_pos += Vector2(player_vel.x * offset, 0)
	else:
		target_pos += Vector2(0, player_vel.y * offset)
		
	character.navigation_agent_2d.target_position = target_pos
	


func Timeout() -> void:
	_new_target()
