extends TileMapLayer

@onready var pickup_map: TileMapLayer = $"."
@onready var coin = preload("res://Scenes/coin.tscn")
@onready var powerup = preload("res://Scenes/power_up.tscn")
@onready var pickup_grid = Grid.new(28, 31)
@onready var flee_tiles = []
const TILE_SIZE = 16
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalBus.reset_pickups.connect(_reset_pickups)
	pickup_map.hide()
	setup_pickups()
			
func setup_pickups() -> void:
	var tiles = pickup_map.get_used_cells()
	var pickup_node = get_node("../Pickups")
	for tile in tiles:
		var tile_data = pickup_map.get_cell_tile_data(tile)
		if tile_data.get_custom_data("Coin"):
			var new_coin = coin.instantiate()
			new_coin.position = Vector2(tile) * TILE_SIZE + Vector2(8, 8)
			new_coin.map_tile = tile
			pickup_node.add_child(new_coin)
			pickup_grid.set_at(tile.x, tile.y, 1)
		if tile_data.get_custom_data("PowerUp"):
			var new_powerup = powerup.instantiate()
			new_powerup.position = Vector2(tile) * TILE_SIZE + Vector2(8, 8)
			new_powerup.map_tile = tile
			pickup_node.add_child(new_powerup)
			flee_tiles.append(tile)
			pickup_grid.set_at(tile.x, tile.y, 2)
		
func _reset_pickups() -> void:
	pickup_grid = Grid.new(28, 31)
	flee_tiles = []
	setup_pickups()
