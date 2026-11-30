extends Beast

@onready var shoot_pos: Node3D = $SpriteObject/ShootPosition
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var projectile_timer: RandomTimer = $ProjectileTimer

@export var projectile_scene: PackedScene
@export var max_projectiles: int = 5

var projectiles := max_projectiles

var wait_shoot_projectile: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	anim_player.play("idle")
	anim_player.animation_finished.connect(_on_animation_finish)
	projectile_timer.start()
	super()
	
func shoot_projectile() -> void:
	var projectile: MovingProjectile = projectile_scene.instantiate()
	projectile.position = shoot_pos.position
	add_child(projectile)

func _on_projectile_timer_timeout() -> void:
	wait_shoot_projectile = true

func _on_animation_finish(name: String) -> void:
	if name == "attak": return
	if wait_shoot_projectile:
		anim_player.play("attak")
		await anim_player.animation_finished	
		projectile_timer.start()
		wait_shoot_projectile = false
	
	anim_player.play("idle")
