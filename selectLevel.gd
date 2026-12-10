extends TextureButton
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var level: int = get_parent().level

func _ready():
	if not GlobalState.UnlockedLevels.has(level):
		self.visible = false
		self.disabled = true
func _pressed():
	self.disabled = true
	sprite.play()
	await sprite.animation_finished
	
	get_tree().change_scene_to_file("res://lvl%d.tscn" % level)
