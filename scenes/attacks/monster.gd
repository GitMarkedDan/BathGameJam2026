extends Node3D

@export var speed := 5.0
@export var stun_time := 2.0

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var interacter: Interactable = $Interactable
@onready var damager: DamageZone = $DamageZone
@onready var sprite: SpriteObject = $SpriteObject

var frozen := false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	anim_player.play("walk")
	
	interacter.hover.connect(func():
		sprite.outline_enabled = true
	)
	
	interacter.unhover.connect(func():
		sprite.outline_enabled = false
	)
	
	interacter.interact.connect(func():
		interacter.disable()
		frozen = true
		damager.enabled = false
		anim_player.play("trip")
		await get_tree().create_timer(stun_time, false).timeout
		anim_player.play_backwards("trip")
		await anim_player.animation_finished
		frozen = false
		interacter.enable()
		anim_player.play("walk")
		damager.enabled = true
	)


func _physics_process(delta: float) -> void:
	if frozen:
		return
		
	var diff = player.global_position - global_position
	diff.y = 0
	var diff_delta := Vector3.ZERO.move_toward(diff, speed * delta)
	global_position += diff_delta
