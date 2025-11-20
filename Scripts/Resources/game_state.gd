class_name GameState extends Resource

var last_move = null
var player: Player
var player_velocity: Array
var enemy_list: Array
var enemy_velocity_list: Array
var enemy_state_list: Array
var map: Grid
var pickup_map: Grid
var enemy_coord_list: Array
var player_coords: Array
var dims: Array
var reward = 0


func _init(player_node: Player, enemies: Array, map_grid: Grid, pickup_grid: Grid) -> void:
	player = player_node
	enemy_list = enemies
	map = map_grid
	dims = map_grid.get_dims()
	update(pickup_grid)
	
func update(pickup_grid: Grid):
	player_coords = player.get_coord_pos()
	player_velocity = player.get_velocity_vals()
	last_move = player.last_move
	enemy_coord_list = []
	enemy_state_list = []
	enemy_velocity_list = []
	for enemy: Enemy in enemy_list:
		enemy_coord_list.append(enemy.get_coord_pos())
		enemy_state_list.append(enemy.get_nn_state())
		enemy_velocity_list.append(enemy.get_velocity_vals())
	pickup_map = pickup_grid
		
func get_initial_data() -> Dictionary:
	return {
		"client_type": "Game",
		"data_type": "GameInit",
		"map": map.get_grid(),
		"map_dims": dims,
		"player": player_coords,
		"player_velocity": player_velocity,
		"enemies": enemy_coord_list,
		"enemy_velocities": enemy_velocity_list,
		"enemy_states": enemy_state_list,
		"pickups": pickup_map.get_grid(),
		"last_move": player.last_move,
		"reward": reward
	}
func get_data() -> Dictionary:
	return {
		"client_type": "Game",
		"data_type": "GameUpdate",
		"player": player_coords,
		"player_velocity": player_velocity,
		"enemies": enemy_coord_list,
		"enemy_velocities": enemy_velocity_list,
		"enemy_states": enemy_state_list,
		"pickups": pickup_map.get_grid(),
		"last_move": last_move,
		"reward": reward
	}
