class_name Player extends CharacterBody3D


const DIMENSION_SPEED_OFFSET := Vector3(1, 0, 2)
const SPEED := 6

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var flasher: AnimationPlayer = $flash
@onready var sprite: Sprite3D = $Sprite
@onready var interact_collider: Area3D = $InteractRange

@export var invulnerable_time: float = 1.5

var health := 100
var invuln_time := 0.0
var facing_dir : Direction = Direction.DOWN
var direction := Vector3.ZERO

var interacterables: Array[Interactable] = []

enum Direction {
	LEFT,
	RIGHT,
	UP,
	DOWN,
}

func _on_interact_range_area_entered(area: Area3D) -> void:
	if area is Interactable:
		if interacterables.is_empty():
			area.hover.emit()
		interacterables.push_back(area)

func _on_interact_range_area_exited(area: Area3D) -> void:
	if area is Interactable:
		if interacterables[0] == area:
			area.unhover.emit()
		interacterables.erase(area)

func _process(delta: float) -> void:
	if !interacterables.is_empty():
		var original_first = interacterables[0]
		interacterables.sort_custom(func(area1: Area3D, area2: Area3D):
			return self.global_position.direction_to(area1.global_position) > self.global_position.direction_to(area2.global_position)
		)
		var new_first = interacterables[0]
		if original_first != new_first:
			original_first.unhover.emit()
			new_first.hover.emit()

func _physics_process(delta: float) -> void:
	invuln_time -= delta;
	if invuln_time <= 0:
		flasher.stop()
	
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_dir:
		if input_dir.y > 0:
			facing_dir = Direction.DOWN
		elif input_dir.x > 0:
			facing_dir = Direction.RIGHT
		elif input_dir.x < 0:
			facing_dir = Direction.LEFT
		else:
			facing_dir = Direction.UP
	
	direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized() * DIMENSION_SPEED_OFFSET
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		
	update_animation()
	update_interacter()
	
	move_and_slide()
	
	if !interacterables.is_empty():
		var interacter := interacterables[0]
		
		if interacter is HoldInteractable:
			if Input.is_action_pressed("interact"):
				interacter.held_duration += delta
				if interacter.held_duration > interacter.duration:
					interacterables[0].interact.emit()
			else:
				interacter.held_duration = 0
		else:
			if Input.is_action_just_pressed("interact"):
				interacterables[0].interact.emit()

func update_interacter() -> void:
	interact_collider.position = get_direction_offset(facing_dir)

func update_animation() -> void:
	anim_player.play(get_animation_name())

func get_direction_offset(dir: Direction) -> Vector3:
	match dir:
		Direction.LEFT: return Vector3.LEFT
		Direction.RIGHT: return Vector3.RIGHT
		Direction.UP: return Vector3.FORWARD
		Direction.DOWN: return Vector3.BACK
	return Vector3.ZERO

func get_animation_name() -> String:
	var type = "idle" if direction.length() == 0 else "walk"
	return type + "_" + get_direction_name(facing_dir)

func get_direction_name(dir: Direction) -> String:
	match dir:
		Direction.LEFT: return "left"
		Direction.RIGHT: return "right"
		Direction.UP: return "up"
		Direction.DOWN: return "down"
	return "Never happens!"

func damage(hp = 10):
	if invuln_time <= 0:
		health -= hp
		invuln_time = invulnerable_time
		flasher.play("flash")
