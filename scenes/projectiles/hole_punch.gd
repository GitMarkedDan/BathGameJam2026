extends Projectile

@onready var anim_player: AnimationPlayer = $AnimationPlayer

signal punched()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	anim_player.play("punch")
	await anim_player.animation_finished
	queue_free()

func _emit_punched():
	punched.emit()
