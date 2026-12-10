extends TouchScreenButton

@export var margin := Vector2(18.0, 18.0)


func _process(_delta: float) -> void:
	if texture_normal == null:
		return
	var tex_size: Vector2 = texture_normal.get_size() * scale
	position = get_viewport_rect().size - tex_size - margin
