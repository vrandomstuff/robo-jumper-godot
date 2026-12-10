extends VirtualJoystick

const MARGIN := 40.0


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	if not visible:
		return
	position = Vector2(34.0, get_viewport_rect().size.y - size.y - MARGIN)
