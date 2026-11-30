class_name Player extends CharacterBody3D


const DIMENSION_SPEED_OFFSET := Vector3(1, 0, 2)
const SPEED := 6
const SPRINT_SPEED_BOOST := 3

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var flasher: AnimationPlayer = $flash
@onready var sprite: Sprite3D = $Sprite
@onready var interact_collider: Area3D = $InteractRange
@onready var floor_pos: Node3D = $FloorPosition
@onready var spinner: Spinner = $SpinnerSprite/SubViewport/Control

@export var invulnerable_time: float = 1.5
@export var max_health: int = 5
@export var max_stamina: float = 2.0

var sprint_overdrive := false

var health := max_health
var stamina := max_stamina
var invuln_time := 0.0
var facing_dir : Direction = Direction.DOWN
var direction := Vector3.ZERO
var can_move := true
var respawn_location: Vector3 = Vector3.ZERO

var locked_in := false

var interacterables: Array[Interactable] = []

var inventory: Array[Item] = []

signal inventory_changed()
signal death()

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

func facing_direction_correct(facing_direction: Direction, direction: Vector2) -> bool:
	if not direction:
		return true
	
	match facing_direction:
		Direction.LEFT: return direction.x < 0
		Direction.RIGHT: return direction.x > 0
		Direction.UP: return direction.y < 0
		Direction.DOWN: return direction.y > 0
	return true

func _new_facing_direction(direction: Vector2) -> Direction:
	if not direction:
		return facing_dir
		
	if direction.y > 0:
		return Direction.DOWN
	elif direction.x > 0:
		return Direction.RIGHT
	elif direction.x < 0:
		return Direction.LEFT
	else:
		return Direction.UP

func _physics_process(delta: float) -> void:
	invuln_time -= delta;
	if invuln_time <= 0:
		flasher.stop()
		
	if not can_move: 
		return
	
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	if not facing_direction_correct(facing_dir, input_dir):
		facing_dir = _new_facing_direction(input_dir)
	
	direction = Vector3(input_dir.x, 0, input_dir.y).normalized() * DIMENSION_SPEED_OFFSET
	
	var speed := SPEED
	
	if Input.is_action_pressed("sprint") && direction && not sprint_overdrive:
		if stamina < 0:
			sprint_overdrive = true
		speed += SPRINT_SPEED_BOOST
		stamina -= delta
	else:
		stamina = clamp(stamina + delta, 0, max_stamina)
		if stamina == max_stamina:
			sprint_overdrive = false
	
	if direction:
		velocity = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		
	update_animation()
	update_interacter()
	
	move_and_slide()
	
	if !interacterables.is_empty():
		var interacter := interacterables[0]
		
		if interacter is HoldInteractable:
			if Input.is_action_just_pressed("interact"):
				spinner.visible = true
			
			if Input.is_action_pressed("interact") && spinner.visible:
				interacter.held_duration += delta
				spinner.set_progress(interacter.held_duration / interacter.duration)
				if interacter.held_duration > interacter.duration:
					interacterables[0].interact.emit()
					spinner.visible = false
			else:
				spinner.visible = false
				interacter.held_duration = 0
		else:
			spinner.visible = false
			if Input.is_action_just_pressed("interact"):
				interacterables[0].interact.emit()
	else:
		spinner.visible = false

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

func damage(hp = 1):
	if invuln_time <= 0:
		spinner.visible = false
		health -= hp
		if health > 0:
			invuln_time = invulnerable_time
			flasher.play("flash")
		else:
			death.emit()
		
func get_item(item: Item):
	inventory.push_back(item)
	inventory_changed.emit(inventory)

func remove_item(item: Item):
	inventory.erase(item)
	inventory_changed.emit(inventory)
