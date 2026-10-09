extends TextureButton
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _pressed():
	sprite.play()
	await sprite.animation_finished
	
	get_tree().change_scene_to_file("res://1.tscn")
