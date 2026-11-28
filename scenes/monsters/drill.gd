extends Beast

@export var min_wait: float = 0.5
@export var max_wait: float = 1.5

@export var radius: Vector2 = Vector2(5.0, 5.0) 

@onready var spin: AnimationPlayer = $spin
@onready var jump: AnimationPlayer = $jump
@onready var timer: Timer = $Timer
@onready var offset: Node3D = $Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spin.play("spin")
	
	randomize_time()
	timer.timeout.connect(do_jump)
	timer.start()
	
	super()

func do_jump() -> void:
	interacter.monitorable = true
	offset.position = Vector3(randf_range(-1.0, 1.0) * radius.x, 0 , randf_range(-1.0, 1.0) * radius.y)
	jump.play("jump")
	await jump.animation_finished
	interacter.monitorable = false
	randomize_time()
	timer.start()

func randomize_time():
	timer.wait_time = randf_range(min_wait, max_wait)
