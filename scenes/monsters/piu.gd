extends Beast

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var beam: Node3D = $MikuBeam
@onready var damage_zone: DamageZone = $MikuBeam/DamageZone
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var projectile_timer: Timer = $ProjectileTimer
@onready var beam_timer: Timer = $ProjectileTimer
@onready var beam_goal: Node3D = $BeamGoal

const DIMENSIONAL_OFFSET := Vector3(1,1,2)

const SPEED = 3
const MAX_DISTANCE = 12

var wait_shoot_projectile: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	miku_beam_off()
	anim_player.play("idle")
	anim_player.animation_finished.connect(_on_animation_finish)
	projectile_timer.timeout.connect(_on_projectile_timer_timeout)
	beam_goal.global_position.y = player.floor_pos.global_position.y
	super()

func _process(delta: float):
	var start := beam.global_position
	start.y = player.floor_pos.global_position.y
	var goal_delta := player.floor_pos.global_position - start
	
	if goal_delta.length() > MAX_DISTANCE:
		goal_delta = goal_delta.normalized() * MAX_DISTANCE
	
	var goal := start + goal_delta
	
	var bonus_speed = player.floor_pos.global_position.distance_to(beam_goal.global_position) / 1.5
	
	beam_goal.global_position = beam_goal.global_position.move_toward(goal, delta * (bonus_speed + SPEED))
	var basis := Basis.looking_at(beam.global_position - beam_goal.global_position)	* Basis.from_euler(Vector3(0, -PI/2, 0))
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
		wait_shoot_projectile = false
		anim_player.play("attak")
		await anim_player.animation_finished
		miku_beam_on()
		beam_timer.start()
		await beam_timer.timeout
		miku_beam_off()
		anim_player.play_backwards("attak")
		await anim_player.animation_finished
		projectile_timer.start()
	anim_player.play("idle")
