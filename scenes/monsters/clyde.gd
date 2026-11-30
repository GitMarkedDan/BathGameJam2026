extends IdleBeast

@export var clydes_blob: Item

@onready var player: Player = get_tree().get_first_node_in_group("player")

var has_item := true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interacter.interact.connect(func():
		if has_item:
			has_item = false
			player.get_item(clydes_blob)
	)
	super()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
