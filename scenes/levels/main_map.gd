@tool
class_name MainMap
extends Node3D

@export var heat_map: Texture2D
@export var map_size: Vector2 = Vector2(375.0, 375.0)

@export var world_origin: Vector2 = Vector2.ZERO

@export var lava_music: AudioStream
@export var shroom_music: AudioStream
@export var corruption_music: AudioStream
@export var gem_music: AudioStream

@export var player_spawn: Node3D

@onready var image := heat_map.get_image()
@onready var audio_player := $AudioStreamPlayer
@onready var player: Player = get_tree().get_first_node_in_group("player")

var active_section: Section

signal section_changed()

enum Section {
	Lava,
	Shroom,
	Corruption,
	Gem,
}

func get_section(pos: Vector3) -> Section:
	var map_radius: Vector2 = map_size / 2
	# we flipped the map, so z gets a negative sign
	var local_pos := Vector2(clamp(pos.x, -map_radius.x, map_radius.x), clamp(pos.z, -map_radius.y, map_radius.y)) - world_origin
	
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
		image.decompress()
	section_changed.connect(func(section: Section):
		match section:
			Section.Corruption:
				audio_player.stream = corruption_music
			Section.Shroom:
				audio_player.stream = shroom_music
			Section.Lava:
				audio_player.stream = lava_music
			Section.Gem:
				audio_player.stream = gem_music
		audio_player.play()
	)
	
	
	if player_spawn:
		player.global_position = player_spawn.global_position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	var new_section := get_section(player.global_position)
	if new_section != active_section:
		section_changed.emit(new_section)
		active_section = new_section
	
