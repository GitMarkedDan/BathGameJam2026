extends Node3D

@export var path_stab_scene: PackedScene
@export var paths: int
@export var delay: float = 0.2
@export var rotation_amount: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var angle_delta = PI / (paths + 1)
	for i in range (1, paths+1):
		spawn_path(rotation_amount + angle_delta * i)
		await wait_if_needed(delay)
	
func spawn_path(angle: float) -> void:
	var path_stab: Node3D = path_stab_scene.instantiate()
	path_stab.rotation.y = angle
	add_child(path_stab)
	
	
func wait_if_needed(time: float):
	if time == 0.0:
		return
	else:
		await get_tree().create_timer(time, false).timeout


func _process(delta: float) -> void:
	if get_child_count() == 0:
		queue_free()
