extends Camera2D

@export var scroll_speed := 60.0

func _process(delta: float) -> void:
	global_position.y -= scroll_speed * delta
