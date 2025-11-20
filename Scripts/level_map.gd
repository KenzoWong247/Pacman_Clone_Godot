extends TileMapLayer

@onready var spawn_marker: Marker2D = $"../Spawn Marker"
@onready var map_grid = Grid.new(28, 31)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for tile in get_used_cells():
		# 1 Means Movable, 0 Means Wall or Unreachable
		map_grid.set_at(tile.x, tile.y, 1)
	
	# For Enemy Spawn Rocks
	map_grid.set_at(13, 12, 0)
	map_grid.set_at(14, 12, 0)
	
	GameManager.SpawnMarker = spawn_marker.global_position
	
	
