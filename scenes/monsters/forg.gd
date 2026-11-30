extends Beast

@export var points: Array[Node3D]
@export var item: Item

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var offset: Node3D = $Offset

var touch_count: int = 0
var has_item := true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	
	# remove the default discover
	interacter.interact.disconnect(interacter.interact.get_connections()[0].callable)
	
	interacter.interact.connect(func():
		interacter.monitorable = false
		if touch_count >= points.size():
			if has_item:
				player.get_item(item)
				has_item = false
			Beastiary.discover(type)
			anim.play("hop")
			await anim.animation_finished
		else:
			var next_point := points[touch_count]
			touch_count += 1
			anim.play("jump")
			await anim.animation_finished
			offset.global_position.x = next_point.global_position.x
			offset.global_position.z = next_point.global_position.z
			anim.play("land")
			await anim.animation_finished
		interacter.monitorable = true
	)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
