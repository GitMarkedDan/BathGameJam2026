@tool
class_name MainMap
extends Node3D

@export var heat_map: Texture2D
@export var map_size: Vector2 = Vector2(500, 500)

@export var world_origin: Vector2 = Vector2.ZERO

@onready var image := heat_map.get_image()

signal zone_entered(Section)

enum Section {
	Lava,
	Shroom,
	Corruption,
	Gem,
}

func get_section(pos: Vector3) -> Section:
	var map_radius: Vector2 = map_size / 2
	var local_pos := -Vector2(clamp(pos.x, -map_radius.x, map_radius.x), clamp(pos.z, -map_radius.y, map_radius.y)) - world_origin
	
	
	var pixel_x := int(floor((0.5 + local_pos.x / map_size.x) * image.get_width()))
	var pixel_y := int(floor((0.5 + local_pos.y / map_size.y) * image.get_height()))
	var pixel = image.get_pixel(pixel_x, pixel_y)

	if pixel.a < 0.1:
		return Section.Corruption
	elif pixel. r > 0.9:
		return Section.Shroom
	elif pixel. g > 0.9:
		return Section.Lava
	else:
		return Section.Gem
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if image.is_compressed():
		print("decompressed!")
		image.decompress()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
