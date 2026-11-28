extends Area3D

@export var destination: PackedScene 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("hello!")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		SceneManager.switch_scene(destination)
