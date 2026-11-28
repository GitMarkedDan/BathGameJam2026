extends Beast

@onready var anim: AnimationPlayer = $AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interacter.interact.connect(func():
		interacter.monitorable = false
		anim.play("squish")
		await anim.animation_finished
		anim.play("RESET")
		interacter.monitorable = true
	)
	
	super()
