extends Beast

@export var min_wait: float = 5.0
@export var max_wait: float = 7.5

@onready var timer: Timer = $Timer
@onready var player: AnimationPlayer = $AnimationPlayer
@onready var damager: DamageZone = $DamageZone


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize_time()
	timer.start()
	super()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	damager.monitoring = true
	interacter.monitorable = false
	player.play("spin")
	await player.animation_finished
	timer.start()
	interacter.monitorable = true
	damager.monitoring = false
	
func randomize_time() -> void:
	timer.wait_time = randf_range(min_wait, max_wait)
