class_name MovingProjectile
extends CharacterBody3D

const FLOOR_GROUP_NAME = "floor"
const PLAYER_GROUP_NAME = "player"

signal touched_floor()

@export var direction := Vector3()
@export var life_span_seconds := 10.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(life_span_seconds).timeout
	queue_free()
	
func _physics_process(delta: float) -> void:
	var collision := move_and_collide(direction * delta)
	if collision:
		var collider := collision.get_collider()
		if collider.is_in_group(FLOOR_GROUP_NAME):
			_on_floor()
		elif collider.is_in_group(PLAYER_GROUP_NAME):
			_on_player(collider)

# Overridable function, called when touching the floor
func _on_floor():
	queue_free()

# Overridable function, called when touching the floor
func _on_player(player: Player):
	player.damage(1)
	queue_free()
