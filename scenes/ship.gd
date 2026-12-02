@tool
extends SpriteObject

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var interacter := $Interactable


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interacter.hover.connect(func():
		outline_enabled = true
	)
	
	interacter.unhover.connect(func():
		outline_enabled = false
	)
	
	interacter.interact.connect(func():
		player.health = player.max_health
	)
	super()
