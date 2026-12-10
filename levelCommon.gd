extends Node2D

const THICKNESS := 32.0

var _wall_bodies: Array[StaticBody2D] = []
var _wall_shapes: Array[RectangleShape2D] = []


func _ready() -> void:
	for i in 4:
		var shape := RectangleShape2D.new()
		var collision := CollisionShape2D.new()
		collision.shape = shape
		var body := StaticBody2D.new()
		body.add_child(collision)
		add_child(body)
		_wall_bodies.append(body)
		_wall_shapes.append(shape)
	_resize_walls()
	get_viewport().size_changed.connect(_resize_walls)


func _resize_walls() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	var walls := [
		{ "pos": Vector2(vp_size.x / 2, -THICKNESS / 2), "size": Vector2(vp_size.x + THICKNESS * 4, THICKNESS) },
		{ "pos": Vector2(vp_size.x / 2, vp_size.y + THICKNESS / 2), "size": Vector2(vp_size.x + THICKNESS * 4, THICKNESS) },
		{ "pos": Vector2(-THICKNESS / 2, vp_size.y / 2), "size": Vector2(THICKNESS, vp_size.y + THICKNESS * 4) },
		{ "pos": Vector2(vp_size.x + THICKNESS / 2, vp_size.y / 2), "size": Vector2(THICKNESS, vp_size.y + THICKNESS * 4) },
	]
	for i in walls.size():
		_wall_bodies[i].position = walls[i].pos
		_wall_shapes[i].size = walls[i].size


func _process(_delta: float) -> void:
	if Input.is_action_pressed("restart"):
		get_tree().reload_current_scene()
