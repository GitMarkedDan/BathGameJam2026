extends Node3D

@export var offset := Vector3(0,0,1)
@export var spike_scene: PackedScene
@export var spikes_radius: int = 10

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_spike(Vector3.ZERO)
	
	for i in range(spikes_radius):
		spawn_spike(offset * (1+i))
	
	for i in range(spikes_radius):
		spawn_spike(-offset * (1+i))

func spawn_spike(pos: Vector3):
	var spike: Node3D = spike_scene.instantiate()
	add_child(spike)
	spike.position = pos

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if get_child_count() == 0:
		queue_free()
