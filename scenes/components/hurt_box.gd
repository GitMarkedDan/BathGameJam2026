class_name DamageZone
extends Area3D

@export var damage: int = 1
@export var enabled: bool:
	set(value): monitoring = value
	get: return monitoring

@onready var player: Player = get_tree().get_first_node_in_group("player")


func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if overlaps_body(player):
		player.damage(damage)
