@tool
extends Path3D

@export var sprite: PackedScene 

@export var group: String = ""
@export var sprite_interval: float = 5.0

@export var randomize_frame: bool = false
@export var max_random_frame: int = 0

@export_tool_button("Generate") var button = generate
@export_tool_button("Clear Children") var button2 = _clear

func generate():
	var total_length := curve.get_baked_length()
	var current_dist := 0.0
	while current_dist < total_length:
		var point := curve.sample_baked(current_dist)
		
		var obj: Node3D = sprite.instantiate()
		obj.position = point		
		if randomize_frame:
			(obj as SpriteObject).frame = randi_range(0, max_random_frame)
		
		add_child(obj)
		obj.owner = get_tree().edited_scene_root
		
		current_dist += sprite_interval

func _clear() -> void:
	for child in get_children():
		if group and child.is_in_group(group):
			child.free()
		else:
			push_warning("Unknown child found! Did you rename group?")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
