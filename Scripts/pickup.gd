extends Node2D

var map_tile: Vector2i

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		# powerup is 1, coin is 0
		SignalBus.pickup_taken.emit(0, map_tile)
		call_deferred("queue_free")
		
