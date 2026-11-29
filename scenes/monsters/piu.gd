extends Beast

@onready var player: Node3D = get_tree().get_first_node_in_group("player")

@onready var beam: Node3D = $MikuBeam
@onready var damage_zone: DamageZone = $MikuBeam/DamageZone
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var projectile_timer: Timer = $ProjectileTimer


@export var projectile_scene: PackedScene

const MAX_DISTANCE = 10

var wait_shoot_projectile: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	anim_player.play("idle")
	anim_player.animation_finished.connect(_on_animation_finish)
	projectile_timer.start()
	projectile_timer.timeout.connect(_on_projectile_timer_timeout)
	super()

func _process(delta: float):
	if false:
		return
	
	var goal := beam.global_position - player.global_position
	if player.global_position.distance_squared_to(beam.global_position) > MAX_DISTANCE^2:
		goal = goal.normalized() * MAX_DISTANCE
	goal.y -= player.get_node("BeamTarget").position.y
	var basis := Basis.looking_at(goal)	* Basis.from_euler(Vector3(0, -PI/2, 0))
	beam.basis = basis

	
func miku_beam_on() -> void:
	beam.visible = true
	damage_zone.enabled = true
	
func miku_beam_off() -> void:
	beam.visible = false
	damage_zone.enabled = false

func _on_projectile_timer_timeout() -> void:
	wait_shoot_projectile = true

func _on_animation_finish(name: String) -> void:
	if name == "attak": return
	if wait_shoot_projectile:
		anim_player.play("attak")
		await anim_player.animation_finished
		miku_beam_on()
		await get_tree().create_timer(3.0).timeout
		miku_beam_off()
		anim_player.play_backwards("attak")
		await anim_player.animation_finished
	projectile_timer.start()
	anim_player.play("idle")
