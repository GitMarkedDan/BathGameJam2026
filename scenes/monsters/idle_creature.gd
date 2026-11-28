class_name IdleBeast
extends Beast

@export var randomize: bool = true
@export var randomize_speed_amount: float = 0.1
@export var anim_players: Array[AnimationPlayer] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for anim_player in anim_players:
		anim_player.play(anim_player.name)
		if randomize:
			anim_player.advance(randf() * anim_player.current_animation_length)
			anim_player.speed_scale = 1 + (randf() - 0.5) * 2 * randomize_speed_amount
	super()
