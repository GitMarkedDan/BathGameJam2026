extends Node3D

@export var row_stab_scene: PackedScene

@export var frequency: float = 0.25
@export var lifespan: float = 3.0
@export var velocity: Vector3

var lifetime: float = 0.0
var last_spike:float = 0.0

var stop: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func spawn_spike_row(pos: Vector3) -> void:
	var row_stab: Node3D = row_stab_scene.instantiate()
	row_stab.position = pos
	add_child(row_stab)
# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(delta: float) -> void:
	
	if stop:
		if get_child_count() == 0:
			queue_free()
		return
	lifetime += delta
	last_spike += delta
	
	if last_spike > frequency:
		spawn_spike_row(lifetime * velocity)
		last_spike = 0.0
		
	if lifetime > lifespan:
		stop = true
