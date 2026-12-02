extends Beast

@export var stalk_zone: Area3D
@export var retreat_point: Node3D
@export var player_offset: Vector3 = Vector3(5, 6, 0)
@export var projectile_scene: PackedScene
@export var cooldown_time: float = 5.0
@export var max_projectiles: int = 7

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var shoot_pos: Node3D = $SpriteObject/ShootPosition
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var projectile_timer: RandomTimer = $ProjectileTimer

const BASE_SPEED = 1
const RETREAT_SPEED = 3

var stalking := true
var near_player := false

var projectiles := max_projectiles

var wait_shoot_projectile: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	anim_player.play("idle")
	anim_player.animation_finished.connect(_on_animation_finish)
	projectile_timer.start()
	
	stalk_zone.body_entered.connect(func(body: Node3D):
		if body is Player:
			near_player = true
	)
	
	stalk_zone.body_exited.connect(func(body: Node3D):
		if body is Player:
			near_player = false
	)
	
	super()
	
func shoot_projectile() -> void:
	var projectile: MovingProjectile = projectile_scene.instantiate()
	add_child(projectile)
	projectile.top_level = true
	projectile.global_position = shoot_pos.global_position
	projectiles -= 1

func _on_projectile_timer_timeout() -> void:
	wait_shoot_projectile = true

func _on_animation_finish(name: String) -> void:
	if name == "attak": return
	if wait_shoot_projectile && stalking && near_player:
		if projectiles != 0:
			anim_player.play("attak")
			await anim_player.animation_finished
		else:
			stalking = false
			var tween := create_tween()
			tween.tween_property(self, "global_position:y", player.global_position.y, 1.0)\
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			await tween.finished
			await get_tree().create_timer(cooldown_time, false)
			var tween2 := create_tween()
			tween2.tween_property(self, "global_position", get_goal(), 1.0)\
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			await tween2.finished
			projectiles = max_projectiles
			stalking = true
		projectile_timer.start()
		wait_shoot_projectile = false
	
	anim_player.play("idle")

func get_goal() -> Vector3:
	return player.global_position + player_offset if near_player else retreat_point.global_position

func _physics_process(delta: float) -> void:
	if not stalking:
		return
		
	var goal := get_goal()
	var speed: float = (BASE_SPEED + global_position.distance_squared_to(goal)) if near_player else RETREAT_SPEED
	global_position = global_position.move_toward(goal, speed * delta)
