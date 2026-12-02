extends Node3D

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var fader: AnimationPlayer = $Fade/AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.death.connect(_on_death)
	
func _on_death():
	player.can_move = false
	fader.play("fade")
	await fader.animation_finished
	var player_height = player.global_position.y
	player.global_position = player.respawn_location
	player.global_position.y = player_height
	player.health = player.max_health
	fader.play_backwards("fade")
	await fader.animation_finished
	player.can_move = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
