extends Node2D

var reward_settings = {
	'coin': 2,
	'died': -15,
	'eat_ghost': 25, 
	'powerup': 15,
	'no_pickup': -0.1, # Not hitting pickups
	'level_finish': 50,
	'game_over': -5,
	'stuck': -0.5 # Running into a wall 
}

@export var pickup_time = 3
@export var powerup_time = 10
@onready var label: Label = $Label
@onready var enemies: Node = $Enemies
@onready var player: Player = $Player
@onready var pickups: Node2D = $Level/Pickups
@onready var level_map: TileMapLayer = $Level/LevelMap
@onready var pickups_map: TileMapLayer = $"Level/Pickups Map"
@onready var lives_label: Label = $"Lives Control/Lives"
@onready var ml_node: Node = $"ML Node"
@onready var power_up_timer: Timer = $"PowerUp Timer"
@onready var warning_timer: Timer = $"Warning Timer"
@onready var pickup_timer: Timer = $"Pickup Timer"
@onready var reward_label: Label = $"Reward Label"
@onready var score = 0
@onready var lives = 3
@onready var total_pickups = 246
@onready var pickup_count = 0
@onready var game_state: GameState
@onready var streak = 1
var game_over_exit = false
var game_over = false
var ignore_rewards = false
var same_reward_count = 1
var last_reward = ""
		
func _ready() -> void:
	label.hide()
	SignalBus.level_reset.connect(_start_round)
	SignalBus.game_lost.connect(_game_over)
	SignalBus.reward_action.connect(_calc_reward)
	SignalBus.gain_points.connect(_add_points)
	SignalBus.player_died.connect(_player_died)
	SignalBus.pickup_taken.connect(_pickup_taken)
	SignalBus.powerup_eaten.connect(_handle_powerup)
	SignalBus.create_score.connect(_create_score_label)
	var enemy_list = enemies.get_children()
	for enemy in enemy_list:
		enemy.flee_tiles = pickups_map.flee_tiles
		enemy.map = pickups_map.pickup_map.get_used_cells()
	game_state = GameState.new(player, enemy_list, level_map.map_grid, pickups_map.pickup_grid)
	lives_label.update_lives(lives)
	if ml_node.enabled:
		reward_label.show()
	else:
		reward_label.hide()
	_start_round()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if ml_node.enabled == true:
			ml_node._send_game_over()
		get_tree().quit()
		
func _start_round() -> void:
	label.set_text("Ready")
	label.show()
	await Utilities.Wait(3)
	label.set_text("Start!")
	await Utilities.Wait(1)
	label.hide()
	SignalBus.start_game.emit()
	ignore_rewards = false
	pickup_timer.start(pickup_time)
	
func _game_over() -> void:
	if not game_over:
		game_over = true
		label.set_text("Game Over")
		label.show()
		if game_over_exit:
			if ml_node.enabled == true:
				print("Reward: %.2f" % game_state.reward)
				ml_node._send_game_over()
			get_tree().quit()
			return
		else:
			await Utilities.Wait(5)
			print("====== Resetting Game ======")
			get_tree().reload_current_scene()

func _add_points(points):
	score += points
	SignalBus.update_score_label.emit()

func _player_died() -> void:
	pickup_timer.stop()
	lives -= 1
	lives_label.update_lives(lives)
	SignalBus.reward_action.emit("died")
	Engine.time_scale = 0.5
	await Utilities.Wait(3)
	Engine.time_scale = 1
	if lives <= 0:
		_calc_reward("game_over")
		SignalBus.game_lost.emit()
		print("You lost. Score: %d. Reward: %.2f" % [score, game_state.reward])
	else:
		SignalBus.level_reset.emit()
	ignore_rewards = true

func get_init_state() -> Dictionary:
	return game_state.get_initial_data()

func get_state() -> Dictionary:
	return game_state.get_data()

func update_state() -> void:
	game_state.update(pickups_map.pickup_grid)
	
func _calc_reward(reward_name: String) -> void:
	if ignore_rewards:
		print("Ignoring reward: ", reward_name)
	else:
		if reward_name in reward_settings.keys():
			same_reward_count = same_reward_count + 1 if last_reward == reward_name else 1
			var reward_val = reward_settings[reward_name]
			game_state.reward += reward_val
			var same_count = "x %d" % same_reward_count if same_reward_count > 1 else ""
			reward_label.set_text("Total Reward: %.2f\nReward: %s %.2f %s" % [game_state.reward, reward_name.capitalize(), reward_val, same_count])
			last_reward = reward_name
		else:
			print("Unknown Reward: ", reward_name)
		
# Keep track of pickups
func _pickup_taken(pickup_type: int, map_tile: Vector2i) -> void:
	# Update data grid for AI. For this 0 means empty space. 1 is Coin 2 is PowerUp
	pickups_map.pickup_grid.set_at(map_tile.x, map_tile.y, 0) 
	pickup_timer.start(pickup_time)
	# 0 is coin, 1 is powerup
	pickup_count += 1
	if pickup_type == 1:
		SignalBus.powerup_eaten.emit()
		SignalBus.reward_action.emit("powerup")
	else:
		_add_points(10)
		SignalBus.reward_action.emit("coin")
	if pickup_count >= total_pickups:
		print("All Items Eaten")
		SignalBus.reward_action.emit("level_finish")
		SignalBus.level_complete.emit()
	
func _reset_streak() -> void:
	streak = 1
		
func _handle_powerup() -> void:
	if power_up_timer.is_stopped():
		_reset_streak()
	power_up_timer.start(powerup_time)
	warning_timer.start(powerup_time - 3)

func _create_score_label(label_position: Vector2) -> void:
	var streak_score = 200 * streak
	var score_node = load("res://Scenes/score_node.tscn").instantiate()
	score_node.global_position = label_position
	get_parent().add_child(score_node)
	score_node.set_score(streak_score)
	SignalBus.gain_points.emit(streak_score)
	streak += 1

func _on_close_button_pressed() -> void:
	game_over_exit = true
	
func _on_power_up_timer_timeout() -> void:
	SignalBus.powerup_expired.emit()
	_reset_streak()

func _on_warning_timer_timeout() -> void:
	SignalBus.powerup_expire_warning.emit()

func _on_pickup_timer_timeout() -> void:
	SignalBus.reward_action.emit("no_pickup")
	pickup_timer.start(1)
