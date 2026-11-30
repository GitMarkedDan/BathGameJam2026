extends Node3D

@export var hole_punch_scene: PackedScene

@onready var player: Player = get_tree().get_first_node_in_group("player")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var hole_punch: Node3D = hole_punch_scene.instantiate()
	add_child(hole_punch)
	hole_punch.global_position.x = player.global_position.x
	hole_punch.global_position.z = player.global_position.z
	await hole_punch.tree_exited
	queue_free()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
