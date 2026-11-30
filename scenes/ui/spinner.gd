class_name Spinner
extends Control

@onready var rect: ColorRect = $ColorRect
@onready var shader_material: ShaderMaterial = rect.material

func set_progress(progress: float) -> void:
	shader_material.set_shader_parameter("progress", progress)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
