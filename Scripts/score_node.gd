extends Node2D

@onready var label: Label = $Label

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	global_position += Vector2(1, -2)

func set_score(score) -> void:
	label.text = str(score)

func _on_timer_timeout() -> void:
	queue_free()
