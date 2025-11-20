class_name Player extends BaseCharacter
enum Mode {Default, Attack}
@onready var player_mode = Mode.Default
@export var speed_modifier = 0
var player_died = false

func _ready() -> void:
	SignalBus.powerup_eaten.connect(_power_up)
	SignalBus.game_lost.connect(_lose_game)
	SignalBus.player_died.connect(_player_died)
	SignalBus.level_reset.connect(_level_reset)
	SignalBus.start_game.connect(_start_game)
	SignalBus.powerup_expired.connect(_powerup_expired)
	speed_mod = speed_modifier

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("up"):
		move_up()
	if Input.is_action_just_pressed("down"):
		move_down()
	if Input.is_action_just_pressed("left"):
		move_left()
	if Input.is_action_just_pressed("right"):
		move_right()
	
	move(_delta)
	
	if player_mode == Mode.Default:
		animated_sprite_2d.play("walk")
	else:
		animated_sprite_2d.play("attack")
	
	if player_died:
		rotate(PI/45)
		scale *= 0.97
		

func _power_up() -> void:
	player_mode = Mode.Attack

func _powerup_expired() -> void:
	player_mode = Mode.Default

func _player_died() -> void:
	set_collision_layer_value(3, false)
	player_mode = Mode.Default
	movement_disabled = true
	await Utilities.Wait(0.5)
	player_died = true
	animated_sprite_2d.flip_h = false
	
# Player death anim
func _lose_game() -> void:
	pass

func _level_reset() -> void:
	global_position = start_pos
	player_died = false
	scale = Vector2(2, 2)
	rotation = 0
	animated_sprite_2d.flip_h = false
	
	
func _start_game() -> void:
	set_collision_layer_value(3, true)
	movement_disabled = false
	current_move = Vector2.RIGHT
	
func get_last_move() -> String:
	return Direction.keys()[last_move]
	
func move_direction(direction: int) -> String:
	match direction:
		Direction.UP:
			move_up()
		Direction.RIGHT:
			move_right()
		Direction.DOWN:
			move_down()
		Direction.LEFT:
			move_left()
	# Return Enum String for label
	return Direction.keys()[direction]
	
