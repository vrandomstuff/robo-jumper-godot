extends Area2D

@export var unlock_level := 2
@export var return_scene := "res://menu.tscn"

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# player.tscn's CharacterBody2D is named "player"
	if body.name != "player":
		return
	if unlock_level not in GlobalState.UnlockedLevels:
		GlobalState.UnlockedLevels.append(unlock_level)
	GlobalState.save()
	get_tree().call_deferred("change_scene_to_file", return_scene)
