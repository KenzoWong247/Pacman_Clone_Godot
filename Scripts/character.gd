class_name BaseCharacter extends CharacterBody2D
enum Direction {UP, RIGHT, DOWN, LEFT}
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var start_pos = global_position
@onready var last_position_delta = get_position_delta()
@onready var stopped_count = 0
const SPEED = 120.0
var speed_mod = 0
var next_move
var current_move = Vector2.RIGHT
var last_move = Direction.RIGHT
var movement_disabled = true
var stuck = true

func move_left() -> void:
	next_move = Vector2.LEFT

func move_right() -> void:
	next_move = Vector2.RIGHT
	
func move_up() -> void:
	next_move = Vector2.UP

func move_down() -> void:
	next_move = Vector2.DOWN

func try_move(direction, offset=50) -> KinematicCollision2D:
	return move_and_collide(direction * offset, true)
	
func move(_delta: float) -> void:
	
	if next_move:
		var collision = try_move(next_move, 50)
		if not collision:
			current_move = next_move
			last_move = _get_move_direction(next_move)
			if next_move == Vector2.LEFT:
				animated_sprite_2d.flip_h = true
			elif next_move == Vector2.RIGHT:
				animated_sprite_2d.flip_h = false
			next_move = Vector2()
			stopped_count = 0
			stuck = false
		else:
			if movement_disabled == false:
				stopped_count = stopped_count + 1 if get_position_delta() == last_position_delta else 0
				if stopped_count > 25:
					if "player" in get_groups() :
						SignalBus.reward_action.emit("stuck")
					stopped_count = 0
					stuck = true
				last_position_delta = get_position_delta()
			
	if current_move:
		velocity = current_move * (SPEED + speed_mod)
	
	if not movement_disabled:
		#move_and_slide() # Movement
		move_and_collide(velocity * _delta)
		
	
func _get_move_direction(movement: Vector2) -> Direction:
	var direction = Vector2.RIGHT
	match(movement):
		Vector2.RIGHT:
			direction = Direction.RIGHT
		Vector2.LEFT:
			direction = Direction.LEFT
		Vector2.UP:
			direction = Direction.UP
		Vector2.DOWN:
			direction = Direction.DOWN
	return direction
			
func get_coord_pos() -> Array:
	var global_coords = (global_position) / GameManager.TILESIZE
	var coords = Vector2i(floori(global_coords.x), floori(global_coords.y)) - Vector2i(2, 2)
	return [coords.x, coords.y]
	
func get_velocity_vals() -> Array:
	var velocity_norm = velocity.normalized()
	return [velocity_norm.x, velocity_norm.y]
