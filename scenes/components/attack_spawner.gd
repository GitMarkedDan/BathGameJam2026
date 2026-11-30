class_name AttackSpawner
extends Node3D

@export var attacks: Array[PackedScene]

@export var phase_1_override: Array[PackedScene]
@export var phase_2_override: Array[PackedScene]
@export var phase_3_override: Array[PackedScene]


func spawn_attack_scene(scene: PackedScene) -> Node3D:
	var attack: Node3D = scene.instantiate()
	add_child(attack)
	return attack
	
func spawn_attack(idx: int) -> Node3D:
	return spawn_attack_scene(attacks[idx])
	
func spawn_attack_and_wait(idx: int) -> void:
	await spawn_attack(idx).tree_exited

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
