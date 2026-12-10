extends Area2D

## Level unlocked when this flag is touched. 0 = the flag's own level + 1.
## The per-instance knob is `level` on the flag root (endFlagRoot.gd).
@export var unlock_level: int = 0
@export var return_scene := "res://menu.tscn"

func _ready() -> void:
	if unlock_level == 0:
		# `owner` is the root of end flag.tscn, regardless of node nesting.
		var flag_root: Node = owner if owner != null else get_parent()
		if "level" in flag_root:
			unlock_level = flag_root.level + 1
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# player.tscn's CharacterBody2D is named "player"
	if body.name != "player":
		return
	if unlock_level not in GlobalState.UnlockedLevels:
		GlobalState.UnlockedLevels.append(unlock_level)
	GlobalState.save()
	get_tree().call_deferred("change_scene_to_file", return_scene)
