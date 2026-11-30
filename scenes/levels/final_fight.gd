extends Area3D

@onready var camera: Camera3D = get_tree().get_first_node_in_group("camera")
@onready var camera_pivot: Node3D = camera.get_parent_node_3d()

@export var camera_distance := 180
@export var walls: Array[CollisionShape3D] = []

signal bossfight_begin()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		bossfight_begin.emit()
		body.locked_in = true
		camera_pivot.top_level = true
		var tween: Tween = camera_pivot.create_tween()
		tween.set_parallel()
		tween.tween_property(camera_pivot, "global_position", global_position, 0.5)
		tween.tween_property(camera, "position:z", camera_distance, 0.5)
		
func uncutscene() -> void:
	camera_pivot.top_level = false
	var tween: Tween = camera_pivot.create_tween()
	tween.set_parallel()
	tween.tween_property(camera_pivot, "position", Vector3.ZERO, 0.5)
	tween.tween_property(camera, "position:z", 120, 0.5)
		
