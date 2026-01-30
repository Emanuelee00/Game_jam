extends Sprite2D

func _ready() -> void:
	_resize()
	get_viewport().size_changed.connect(_resize)

func _resize() -> void:
	var size := get_viewport_rect().size
	var tex := texture.get_size()
	scale = Vector2(
		size.x / tex.x,
		size.y / tex.y
	)
