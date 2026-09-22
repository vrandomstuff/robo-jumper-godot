extends TouchScreenButton

const MARGIN := 18.0


func _ready() -> void:
	if texture_normal == null:
		return
	var tex_size: Vector2 = texture_normal.get_size() * scale
	position = get_viewport_rect().size - tex_size - Vector2(MARGIN, MARGIN)
