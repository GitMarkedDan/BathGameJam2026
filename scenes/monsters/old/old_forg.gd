extends Beast

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var offset: Node3D = $Offset

const RANGE := 10

var touch_count: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	
	# remove the default discover
	interacter.interact.disconnect(interacter.interact.get_connections()[0].callable)
	
	interacter.interact.connect(func():
		interacter.monitorable = false
		if touch_count >= 3:
			Beastiary.discover(type)
			anim.play("hop")
			await anim.animation_finished
		else:
			touch_count += 1
			anim.play("jump")
			await anim.animation_finished
			if touch_count == 3:
				offset.position = Vector3.ZERO
			else:
				offset.position = Vector3(2 * (randf() - 0.5) * RANGE, 0, 2 * (randf() - 0.5) * RANGE)
			anim.play("land")
			await anim.animation_finished
		interacter.monitorable = true
	)





# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
