extends Node

@export var default_scene: PackedScene
@export var debug_scene: PackedScene

var backup_scenes: Array[Node] = []
var scene: Node

func clear_backup_scenes():
	for b_scene in backup_scenes:
		get_tree().get_root().remove_child(b_scene)

func exit_into_scene(packed_scene: PackedScene):
	clear_backup_scenes()
	switch_scene(packed_scene)

func load_backup_scene(backup_scene: PackedScene):
	backup_scenes.push_back(_load_scene(backup_scene))

func switch_scene(packed_scene: PackedScene):
	get_tree().get_root().remove_child(scene)
	scene = _load_scene(packed_scene)
	
func _load_scene(scene: PackedScene) -> Node:
	var loaded_scene := scene.instantiate()
	get_tree().get_root().add_child(loaded_scene)
	return loaded_scene

	# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	scene = get_tree().get_current_scene()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
