@tool
extends Node

@export var decoration_scene: PackedScene

@export_category("Map Settings")
@export var main_map: MainMap
@export var ground_size := Vector2(375.0, 375.0)

@export_category("Generation Settings")
@export var random_seed := 12345

@export var count := 500
@export var height := 1.516
@export var randomize_frame := false
@export var max_frame: int = 0
@export var group_name: String
@export var section: MainMap.Section = MainMap.Section.Shroom

@export_category("Generate")
@export_tool_button("Generate") var generate_button = _generate_grass
@export_tool_button("Clear") var clear_button = _clear

const GRASS_GROUP := "grass"

func _generate_grass():
	_clear()

	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed

	for i in range(count):
		var obj := decoration_scene.instantiate() as Node3D
		obj.add_to_group(group_name)
		add_child(obj)

		# Keep generated nodes when the scene is saved.
		obj.owner = get_tree().edited_scene_root
		obj.visible = true
		obj.position = get_pos_in_section(rng, height, MainMap.Section.Shroom)
		if randomize_frame:
			obj.frame = rng.randi_range(0, max_frame)

func get_pos_in_section(rng: RandomNumberGenerator, height: float, section: MainMap.Section) -> Vector3:
	var pos := Vector3(
		rng.randf_range(-ground_size.x / 2.0, ground_size.x / 2.0),
		height,
		rng.randf_range(-ground_size.y / 2.0, ground_size.y / 2.0)
	)
	
	if main_map.get_section(pos) == section:
		return pos
	return get_pos_in_section(rng, height, section)
	
func _clear() -> void:
	for child in get_children():
		if child.is_in_group(GRASS_GROUP):
			child.free()
