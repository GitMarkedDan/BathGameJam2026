extends Node3D

var progress = 0

@export var attackers: Array[AttackSpawner] 
@export var interacter: Interactable
@export var sprite: SpriteObject

@export var monster_scene: PackedScene
@export var monster_spawner: Node3D

@export var backoff_attacker: AttackSpawner
@export var backoff_attack: PackedScene

@export var win_scene: PackedScene
@export var lose_scene: PackedScene

@onready var timer: RandomTimer = $Timer
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var evil_zone := $EvilZone
@onready var player: Player = get_tree().get_first_node_in_group("player")

@onready var walls: Array[CollisionShape3D] = [
	$wall/CollisionShape3D,
	$wall2/CollisionShape3D,
	$wall3/CollisionShape3D,
	$wall4/CollisionShape3D
]

const COOLDOWN_TIME := 20.0

var total_attacks: Array[PackedScene] = []
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interacter.interact.connect(func():
		if progress == 2:
			SceneManager.exit_into_scene(win_scene)
			return
		elif progress == 1:
			timer.min_wait -= 0.5
		else:
			timer.max_wait -= 0.5
		
		progress += 1
		calculate_attacks()
		if progress == 2:
			spawn_monster()
		anim_player.play("hit")
		backoff_attacker.spawn_attack_scene(backoff_attack)
		await anim_player.animation_finished
		await get_tree().create_timer(COOLDOWN_TIME, false).timeout
		anim_player.play("return")
	)
	
	interacter.hover.connect(func():
		sprite.outline_enabled = true
	)
	
	interacter.unhover.connect(func():
		sprite.outline_enabled = false
	)
	
	calculate_attacks()
	
	evil_zone.bossfight_begin.connect(func():
		for wall in walls:
			wall.disabled = false
		timer.start()
		player.death.connect(func():
			SceneManager.exit_into_scene(lose_scene)
		)
	)
	
	timer.timeout.connect(_on_timer_timeout)

func calculate_attacks():
	total_attacks = []
	for attacker in attackers:
		total_attacks.append_array(get_attacker_attacks(attacker))

func get_attacker_attacks(attacker: AttackSpawner):
	var test_arr := []
	match progress:
		0:
			test_arr = attacker.phase_1_override
		1:
			test_arr = attacker.phase_2_override
		2:
			test_arr = attacker.phase_3_override
	if test_arr.size() == 0:
		return attacker.attacks
	return test_arr

func spawn_monster():
	var monster: Node3D = monster_scene.instantiate()
	monster_spawner.add_child(monster)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func spawn_attack() -> void:
	var attack := total_attacks[randi_range(0, total_attacks.size() - 1)]
	
	var attacker_idx := 0
	var idx_in_attacker := 0
	for attacker in attackers:
		var idx := attacker.attacks.find(attack)
		if idx != -1:
			idx_in_attacker = idx
			break
		attacker_idx += 1
		
	attackers[attacker_idx].spawn_attack(idx_in_attacker)

func _on_timer_timeout() -> void:
	spawn_attack()
