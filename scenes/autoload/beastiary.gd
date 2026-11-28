extends Node

var discovered: Dictionary[BeastData, Variant] = {}
var logs: Dictionary[BeastData, String] = {}

signal beast_discovered()

func discover(beast: BeastData) -> void:
	discovered[beast] = null
	logs[beast] = ""
	beast_discovered.emit(beast)

func update_desc(beast: BeastData, str: String) -> void:
	logs[beast] = str
