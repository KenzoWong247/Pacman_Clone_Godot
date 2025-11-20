extends Node2D

var map_tile: Vector2i

# Called when the node enters the scene tree for the first time.
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		# 1 is powerup, 0 is coin
		SignalBus.pickup_taken.emit(1, map_tile)
		call_deferred("queue_free")
		
