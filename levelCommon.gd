extends Node2D


func _ready() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	var thickness := 32.0
	var walls := [
		{ "pos": Vector2(vp_size.x / 2, -thickness / 2), "size": Vector2(vp_size.x + thickness * 4, thickness) },
		{ "pos": Vector2(vp_size.x / 2, vp_size.y + thickness / 2), "size": Vector2(vp_size.x + thickness * 4, thickness) },
		{ "pos": Vector2(-thickness / 2, vp_size.y / 2), "size": Vector2(thickness, vp_size.y + thickness * 4) },
		{ "pos": Vector2(vp_size.x + thickness / 2, vp_size.y / 2), "size": Vector2(thickness, vp_size.y + thickness * 4) },
	]
	for w in walls:
		var body := StaticBody2D.new()
		body.position = w.pos
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = w.size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
func _process(_delta: float) -> void:
	if Input.is_action_pressed("restart"):
		get_tree().reload_current_scene()
