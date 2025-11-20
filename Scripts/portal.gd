extends Node2D
@onready var teleport_site: Marker2D = $Marker2D


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("characters"):
		body.global_position = teleport_site.global_position
