extends Area3D

const red_zone = preload("res://scenes/levels/red_zone.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("hello!")
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		SceneManager.switch_scene(red_zone)
