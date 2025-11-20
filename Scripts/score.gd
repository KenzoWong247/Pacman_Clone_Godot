extends Label

@onready var main: Node2D = $"../.."

func _ready() -> void:
	SignalBus.update_score_label.connect(set_score)
	
func set_score() -> void:
	set_text("Score: " + str(main.score))
