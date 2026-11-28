class_name HoldInteractable extends Interactable

@export var duration: int

var held_duration = 0

func _ready() -> void:
	unhover.connect(func():
		held_duration = 0
	)
