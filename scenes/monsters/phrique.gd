extends Beast

@export var dirt_nuke: PackedScene
@export var dirt_chunk: PackedScene

@export var carrot_item: Item

@export var music_farest: int = 80
@export var attack_range: int = 80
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
	
	var distance := player.global_position.distance_to(global_position)
	
	var weight := inverse_lerp(music_farest, music_closest, clamp(distance, music_closest, music_farest))
	if not evil:
		weight = 0
		
	var pitch: float = lerp(1.01, fastest, weight)
	
	var pitch_effect = AudioServer.get_bus_effect(phrique_bus_idx, 0)
	pitch_effect.pitch_scale = 1.0 / pitch
	audio_player.pitch_scale = pitch
	
	AudioServer.set_bus_volume_db(music_bus_idx, lerp(0, -72, weight))

func should_kick() -> bool:
	return evil && player.global_position.distance_squared_to(global_position) < attack_range ** 2

func _on_timer_timeout():
	if should_kick():
		anim_player.play("kick")
		await anim_player.animation_finished
		if randi_range(0, 1) == 0:
			spawn_chunks()
		else:
			spawn_dook()
	timer.start()
	
func spawn_dook():
	var projectile: Node3D = dirt_nuke.instantiate()
	add_child(projectile)
	projectile.global_position = player.floor_pos.global_position

const CHUNKS = 12
const MAX_RADIUS = 7.5
var MAX_DELAY = 0.5
func spawn_chunks():
	for i in range(CHUNKS):
		get_tree().create_timer(randf_range(0, MAX_DELAY)).timeout.connect(func():
			var projectile: Node3D = dirt_chunk.instantiate()
			add_child(projectile)
			projectile.global_position = player.floor_pos.global_position + Basis.from_euler(Vector3(0, randf_range(0, TAU), 0)) * Vector3.FORWARD * MAX_RADIUS * sqrt(randf())
		)
