class_name Enemy extends BaseCharacter
enum EnemyTypes {Follow, Ambush, Patrol, Random}
enum Colors {Default, Red, Blue, Green, Faded}
@export var player: CharacterBody2D
@export var enemy_type = EnemyTypes.Random
@export var aggro_dist = 5
@export var start_delay = 10
@export var attack_range = 3
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var navigation_agent_2d: NavigationAgent2D = $NavigationAgent2D
@onready var state_machine: StateMachine = $StateMachine
var map = []
var flee_tiles = []
var flee_warning = false
var in_spawn = true

func _ready() -> void:
	SignalBus.powerup_eaten.connect(_trigger_flee)
	SignalBus.powerup_expired.connect(_powerup_expired)
	SignalBus.level_reset.connect(_level_reset)
	SignalBus.player_died.connect(_player_died)
	SignalBus.start_game.connect(_start_game)
	SignalBus.powerup_expire_warning.connect(_flee_warning)
	default_color()
	
func _physics_process(_delta: float) -> void:
	if state_machine.current_state:
		state_machine.current_state.Physics_Update(_delta)
		
	if movement_disabled:
		return
	if NavigationServer2D.map_get_iteration_id(navigation_agent_2d.get_navigation_map()) == 0:
		return
	if navigation_agent_2d.is_navigation_finished():
		return
		
	var move_direction = get_next_path_direction()
	if state_machine.current_state is RespawnState:
		move_direction = get_next_path_direction()
	#if state_machine.current_state is AttackState and get_player_distance() <= 1 * GameManager.TILESIZE + GameManager.HALFTILE:
		#move_direction = get_player_direction()
	
	if abs(move_direction.x) > abs(move_direction.y):
		if move_direction.x > 0:
			move_right()
		else:
			move_left()
	else:
		if move_direction.y > 0:
			move_down()
		else:
			move_up()
			
	move(_delta)
	
func default_color() -> void:
	var mod = Color(1, 1, 1)
	match enemy_type:
		EnemyTypes.Ambush:
			mod = Color(3, 0.25, 0) # Red
		EnemyTypes.Patrol:
			mod = Color(2, 1, 0) # Green
		EnemyTypes.Random:
			mod = Color(0, 0.5, 1) # Purple
	animated_sprite_2d.modulate = mod
			
func flee_color() -> void:
	var mod = Color(0, 0.6, 1)
	animated_sprite_2d.modulate = mod
	
func respawn_color() -> void:
	var mod = Color(1, 1, 1, 0.75)
	animated_sprite_2d.modulate = mod
	
# In Script Connections
func _trigger_flee() -> void:
	if state_machine.current_state is not RespawnState and state_machine.current_state is not IdleState:
		state_machine.change_state("flee", "Powerup Picked Up")
		
func _flee_warning() -> void:
	if state_machine.current_state is FleeState:
		flee_warning = true

func _powerup_expired() -> void:
	if state_machine.current_state is FleeState:
		state_machine.change_state("default", "Powerup Expired")

func _player_died() -> void:
	movement_disabled = true
	hide()

# Node Connections
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		#print(get_type_string() + " Hit Player")
		if state_machine.current_state is FleeState:
			state_machine.change_state("respawn", "Eaten by Player")
			SignalBus.reward_action.emit("eat_ghost")
			SignalBus.create_score.emit(global_position)
		elif state_machine.current_state is not RespawnState:
			print("------------------ Player Died ------------------")
			SignalBus.player_died.emit() # Game Manager Handles Level Resets
			
func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("respawn") and state_machine.current_state is RespawnState:
		state_machine.change_state("default", "Enemy Reached Spawn")
		in_spawn = true
		
func _level_reset() -> void:
	state_machine.change_state("idle", "Level Reset")
	state_machine.timer.stop()
	global_position = start_pos
	navigation_agent_2d.target_position = start_pos
	animated_sprite_2d.flip_h = false
	show()
	# Game Manager triggers _start_game() from Main

func _start_game() -> void:
	# Called from Main
	state_machine.change_state("idle", "Game Start")
	# Idle State enables movement on exit

func get_player_distance() -> float:
	return global_position.distance_to(player.global_position)

func get_player_direction() -> Vector2:
	return global_position.direction_to(player.global_position)
	
func get_next_path_direction() -> Vector2:
	return global_position.direction_to(navigation_agent_2d.get_next_path_position())
	
func nav_finished() -> bool:
	return navigation_agent_2d.is_navigation_finished()

func get_type_string() -> String:
	return EnemyTypes.keys()[enemy_type] + " Enemy"
	
func get_nn_state() -> int:
	if state_machine.current_state is FleeState:
		return 2
	elif state_machine.current_state is RespawnState:
		return 0
	else:
		return 1
