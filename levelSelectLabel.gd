@tool
extends Label

func _process(_delta):
	text = "Level %d" % get_parent().get_parent().level
