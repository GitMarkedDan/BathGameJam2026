@tool
extends Node

@export_category("Map Settings")
@export var main_map: MainMap
@export var ground_size := Vector2(500.0, 500.0)

@export_category("Generation Settings")
@export var random_seed := 12345
@export var obj: Node3D
@export var count := 500
@export var height := 1.516
@export var frame: int = 1
@export var section: MainMap.Section = MainMap.Section.Shroom

@export_category("Generate")
@export var generate_decorations: bool:
	set(value):
		if value:
			print("hi")
			_generate_grass()
	get: return false
	
@export var clear_decorations: bool:
	set(value):
		if value:
			_clear()
	get: return false

const GRASS_GROUP := "grass"

func _generate_grass():
	_clear()

	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed

	for i in range(count):
		var grass := obj.duplicate() as SpriteObject
		grass.add_to_group(GRASS_GROUP)
		add_child(grass)

		# Keep generated nodes when the scene is saved.
		grass.owner = get_tree().edited_scene_root
		grass.visible = true
		grass.position = get_pos_in_section(rng, height, MainMap.Section.Shroom)
		grass.frame = rng.randi_range(0, 7)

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
