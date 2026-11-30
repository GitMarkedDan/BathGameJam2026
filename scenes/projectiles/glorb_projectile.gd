extends MovingProjectile

@onready var anim_player = $AnimationPlayer

const DIRECTION = Vector3(-.17, -.12, 0)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	direction = DIRECTION.normalized() * 10
	
func _on_floor():
	direction = Vector3.ZERO
	anim_player.play("splat")
	await anim_player.animation_finished
	queue_free()
