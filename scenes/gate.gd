extends Node3D

@export var items: Array[Item] = []

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var sprite: SpriteObject = $SpriteObject 
@onready var interacter: Interactable = $Interactable 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interacter.hover.connect(func():
		sprite.outline_enabled = true
	)
	
	interacter.unhover.connect(func():
		sprite.outline_enabled = false
	)
	
	interacter.interact.connect(func():
		if can_interact():
			for item in items:
				player.remove_item(item)
			interacter.disable()
			var tween: Tween = create_tween()
			tween.tween_property(sprite, "alpha", 1, 2)
			await tween.finished
			queue_free()
	)
	
	player.inventory_changed.connect(func(inventory):
		if can_interact():
			sprite.outline_color = Color.WHITE
	)

func can_interact() -> bool:
	return items.all(player.inventory.has)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
