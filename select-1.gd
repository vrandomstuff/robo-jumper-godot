extends TextureButton
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
func _ready():
	# DEBUG DO NOT PUT IN RELEASE
	# get_tree().change_scene_to_file("res://1.tscn")
	# end debug
	if not GlobalState.UnlockedLevels.has(1):
		self.visible = false
		self.disabled = true
func _pressed():
	self.disabled = true
	sprite.play()
	await sprite.animation_finished
	
	get_tree().change_scene_to_file("res://1.tscn")
