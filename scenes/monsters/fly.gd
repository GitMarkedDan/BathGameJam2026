extends Beast

@export var stalk_zone: Area3D
@export var retreat_point: Node3D
@export var charge_time: float = 1.0
@export var player_offset: Vector3 = Vector3(10, 5, 0)
@export var height_charge_offset: float = 2.0

@export var attack_time: float = 0.5
@export var spin_delay: float = 0.1
@export var spin_time: float = 0.1


@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var hurtbox: DamageZone = $DamageZone
@onready var timer: RandomTimer = $RandomTimer

var facing_left := true

var stalking := true
var near_player := false

const BASE_SPEED = 1
const RETREAT_SPEED = 10

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	stalk_zone.body_entered.connect(func(body: Node3D):
		if body is Player:
			near_player = true
	)
	
	stalk_zone.body_exited.connect(func(body: Node3D):
		if body is Player:
			near_player = false
	)
	
	super()
	
func attack() -> void:
	stalking = false
	
	var final_player_offset := player_offset
	final_player_offset.x *= -1
	
	var attack_pos := player.global_position + Vector3.UP * height_charge_offset
	var final_pos := attack_pos + final_player_offset
	
	await get_tree().create_timer(charge_time, false).timeout
	hurtbox.enabled = true
	sprite.frame = 1
	
	var tween: Tween = create_tween()
	tween.set_parallel()
	tween.tween_property(self, "global_position:x", attack_pos.x, attack_time)
	tween.tween_property(self, "global_position:y", attack_pos.y, attack_time)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position:z", attack_pos.z, attack_time)
	await tween.finished
	
	
	
	var tween2: Tween = create_tween()
	tween2.set_parallel()
	tween2.tween_property(self, "global_position:x", final_pos.x, attack_time)
	tween2.tween_property(self, "global_position:y", final_pos.y, attack_time)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween2.tween_property(self, "global_position:z", final_pos.z, attack_time)
	tween2.tween_subtween(flip_tween(spin_time)).set_delay(spin_delay)
	tween2.tween_callback(func():
		hurtbox.enabled = false
		sprite.frame = 0
	).set_delay(spin_delay + spin_time/2)
	await tween2.finished
	
	player_offset = final_player_offset
	
	stalking = true
	# Charge!!!

func flip_tween(dura) -> Tween:
	var tween = create_tween()
	tween.tween_property(self, "rotation:y", PI/2, dura/2)	
	tween.tween_callback(func():
		sprite.flip_h = not sprite.flip_h
	)
	tween.tween_property(self, "rotation:y", 0, dura/2)
	return tween
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if not stalking:
		return
		
	var goal := player.global_position + player_offset if near_player else retreat_point.global_position
	var speed: float = (BASE_SPEED + global_position.distance_squared_to(goal)) if near_player else RETREAT_SPEED
	global_position = global_position.move_toward(goal, speed * delta)


func _on_random_timer_timeout() -> void:
	if near_player:
		attack()
	timer.start()
