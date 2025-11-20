class_name Grid
var grid: Array
var x_dim: int
var y_dim: int

func _init(x_len: int, y_len: int) -> void:
	grid.resize(x_len * y_len)
	grid.fill(0)
	x_dim = x_len
	y_dim = y_len
	
func set_at(x: int, y: int, value) -> void:
	grid[x + y * x_dim] = value
	
func get_at(x: int, y: int):
	return grid[x + y * x_dim]
	
func get_grid() -> Array:
	return grid

func get_dims() -> Array:
	return [x_dim, y_dim]
	
func print_grid() -> void:
	for i in range(0, y_dim):
		var output = ""
		for j in range(0, x_dim):
			output += " " + str(get_at(j, i))
		print(output)
	
	
