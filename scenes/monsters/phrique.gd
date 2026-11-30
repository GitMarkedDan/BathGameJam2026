extends Beast

@export var dirt_nuke: PackedScene
@export var carrot_item: Item

@export var music_farest: int = 20
@export var music_closest: int = 5
@export var fastest: float = 3.0

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var timer: Timer = $Timer
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D

var has_carrot = true
var evil = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)
	interacter.interact.connect(func():
		if has_carrot:
			has_carrot = false
			player.get_item(carrot_item)
		evil = not evil
		audio_player.volume_db = -91023 if not evil else 0
	)
	super()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var phrique_bus_idx := AudioServer.get_bus_index("Phrique")
	var music_bus_idx := AudioServer.get_bus_index("Music")
	
	var weight := 1-inverse_lerp(music_closest, music_farest, clamp(player.global_position.distance_to(global_position), music_closest, music_farest))
	if not evil:
		weight = 0
		
	var pitch: float = lerp(1.01, fastest, weight)
	
	var pitch_effect = AudioServer.get_bus_effect(phrique_bus_idx, 0)
	pitch_effect.pitch_scale = 1.0 / pitch
	audio_player.pitch_scale = pitch
	
	AudioServer.set_bus_volume_db(music_bus_idx, lerp(0, -72, weight))

func should_kick() -> bool:
	return evil && player.global_position.distance_squared_to(global_position) < music_farest^2

func _on_timer_timeout():
	if should_kick():
		anim_player.play("kick")
		await anim_player.animation_finished
		spawn_projectile()
	timer.start()
	
func spawn_projectile():
	var projectile: Node3D = dirt_nuke.instantiate()
	add_child(projectile)
	projectile.global_position = player.floor_pos.global_position
