class_name RandomTimer
extends Timer

@export var min_wait: float
@export var max_wait: float


func randomize_time() -> void:
	wait_time = randf_range(min_wait, max_wait)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize_time()
	timeout.connect(randomize_time)
