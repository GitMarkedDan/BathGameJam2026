extends Node3D

@export var spike_scene: PackedScene
@export var spikes_num: int = 10
@export var skip_spikes_count = 0
@export var gap: float = 2.0
@export var delay: float = 0.0

var ready_to_delete = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(skip_spikes_count, spikes_num + skip_spikes_count):
		spawn_spike(Vector3.FORWARD * gap * i)
		await wait_if_needed(delay)
	ready_to_delete = true

func spawn_spike(pos: Vector3):
	var spike: Node3D = spike_scene.instantiate()
	add_child(spike)
	spike.position = pos
	
func wait_if_needed(time: float):
	if time == 0.0:
		return
	else:
		await get_tree().create_timer(time, false).timeout

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if get_child_count() == 0 && ready_to_delete:
		queue_free()
