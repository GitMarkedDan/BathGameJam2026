class_name Beast
extends Node3D

@export var type: BeastData
@export var interacter: Interactable
@export var sprite: SpriteObject

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Beastiary.beast_discovered.connect(func(beast_type):
		if beast_type == type:
			sprite.outline_color = Color.DIM_GRAY
	)
	
	interacter.interact.connect(func():
		Beastiary.discover(type)
	)
	
	interacter.hover.connect(func():
		sprite.outline_enabled = true
	)
	
	interacter.unhover.connect(func():
		sprite.outline_enabled = false
	)
