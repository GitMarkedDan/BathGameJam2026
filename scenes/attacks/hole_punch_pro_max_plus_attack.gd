extends Node3D

@export var hole_punch_scene: PackedScene
@export var full_circle_stab_scene: PackedScene
@export var full_circle_stab_height: float = 3.26

@onready var player: Player = get_tree().get_first_node_in_group("player")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player_pos = player.global_position
	var hole_punch: Node3D = hole_punch_scene.instantiate()
	add_child(hole_punch)
	hole_punch.global_position.x = player_pos.x
	hole_punch.global_position.z = player_pos.z
	await hole_punch.punched
	
	var full_circle: Node3D = full_circle_stab_scene.instantiate()
	add_child(full_circle)
	full_circle.global_position.x = player_pos.x
	full_circle.global_position.z = player_pos.z
	full_circle.global_position.y = full_circle_stab_height
	
	await full_circle.tree_exited
	
	queue_free()


func _process(delta: float) -> void:
	if get_child_count() == 0:
		queue_free()
