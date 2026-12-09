extends Label

@onready var player: CharacterBody2D = $"../player"

func _process(_delta) -> void:
	self.text = "Jetpack uses: %s" % player.jetpackUses
	
