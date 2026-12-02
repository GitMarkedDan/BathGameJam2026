@tool
class_name MainMap
extends Node3D

@export var heat_map: Texture2D
@export var map_size: Vector2 = Vector2(375.0, 375.0)

@export var world_origin: Vector2 = Vector2.ZERO

@export var player_spawn: Node3D

@onready var image := heat_map.get_image()
@onready var player: Player = get_tree().get_first_node_in_group("player")

@export_category("Music")
@export var music_switch_time: float = 0.5
@export var music_player: AudioStreamPlayer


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
		
	if Engine.is_editor_hint():
		return
	
	music_player.play()
	section_changed.connect(func(new_section: Section):
		var playback := music_player.get_stream_playback() as AudioStreamPlaybackInteractive
		if playback:
			playback.switch_to_clip_by_name(get_audio(new_section))
		else:
			push_error("AJKSLHDLJKSA")
	)
	
	if player_spawn:
		player.respawn_location = player_spawn.global_position
		player.global_position = player_spawn.global_position

func get_audio(section: Section) -> String:
	match section:
		Section.Corruption:
			return "Corrupt"
		Section.Shroom:
			return "Shroom"
		Section.Lava:
			return "Lava"
		Section.Gem:
			return "Gem"
	return ""

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	var new_section := get_section(player.global_position)
	if new_section != active_section:
		section_changed.emit(new_section)
		active_section = new_section
	
