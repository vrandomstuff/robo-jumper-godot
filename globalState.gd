extends Node

var UnlockedLevels := [1]
var Coins := 0

func save():
	var configFile = ConfigFile.new()
	configFile.set_value("save", "coins", Coins)
	configFile.set_value("save", "unlockedLevels", UnlockedLevels)
	configFile.save("user://save.cfg")
func loadSave():
	var saveFile := ConfigFile.new()
	var err := saveFile.load("user://save.cfg")
	if err == OK:
		GlobalState.UnlockedLevels = saveFile.get_value("save","unlockedLevels", [1])
		GlobalState.Coins = saveFile.get_value("save", "coins", 0)
	GlobalState.save()

func _ready() -> void:
	loadSave()
