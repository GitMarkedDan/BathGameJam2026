extends Node

@export var default_scene: PackedScene
@export var debug_scene: PackedScene

var scene: Node

func switch_scene(packed_scene: PackedScene):
	var loaded_scene := packed_scene.instantiate()
	
	get_tree().get_root().remove_child(scene)
	get_tree().get_root().add_child(loaded_scene)
	
	scene = loaded_scene

	# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var packed_scene := debug_scene if debug_scene else default_scene
	scene = packed_scene.instantiate()
	get_tree().get_root().add_child.call_deferred(scene)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
