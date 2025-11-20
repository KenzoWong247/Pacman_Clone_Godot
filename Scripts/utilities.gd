extends Node

func Wait(seconds: float, ignore_engine_scale: bool = true) -> void:
	if get_tree():
		await get_tree().create_timer(seconds, false, false, ignore_engine_scale).timeout
	else:
		print("Failed to wait")
