extends Node

@export_file("*.tscn") var default_scene

@export var debug_map: Node

static var scene: Node

func switch_scene(packed_scene: PackedScene):
	var loaded_scene := packed_scene.instantiate()
	
	get_tree().get_root().remove_child(scene)
	get_tree().get_root().add_child(loaded_scene)
	
	scene = loaded_scene

	# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if debug_map:
		scene = debug_map
	else:
		var loaded_scene: = load(default_scene)
		scene = loaded_scene.instantiate()
		get_tree().get_root().add_child.call_deferred(scene)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
