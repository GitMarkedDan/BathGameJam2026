extends Beast

@onready var player: CharacterBody3D = get_tree().get_first_node_in_group("player")
@onready var timer: Timer = $Timer

const FAR_DISTANCE = 5
const CLOSE_DISTANCE = 2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer.timeout.connect(update_sprite)
	super()
	
	
func update_sprite() -> void:
	var dist: float = player.global_position.x - global_position.x
	
	var frame_id := 4 if dist < -FAR_DISTANCE else\
		3 if dist < -CLOSE_DISTANCE else\
		2 if dist < CLOSE_DISTANCE else\
		1 if dist < FAR_DISTANCE else\
		0
		
	sprite.frame = frame_id
