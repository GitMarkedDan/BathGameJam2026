extends Projectile

@onready var anim_player: AnimationPlayer = $AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	anim_player.play("stab")
	await anim_player.animation_finished
	queue_free()
