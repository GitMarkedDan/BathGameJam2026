class_name Player extends CharacterBody3D

const DIMENSION_SPEED_OFFSET = Vector2(1, 2)
const SPEED = 5.0

@onready var anim_player : AnimationPlayer = $AnimationPlayer
@onready var sprite : Sprite3D = $Sprite



enum Direction {
	LEFT,
	RIGHT,
	UP,
	DOWN,
}


var facing_dir : Direction = Direction.DOWN
var direction := Vector3.ZERO

func _process(delta: float) -> void:
	pass
	

func _physics_process(delta: float) -> void:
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
	
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
	
	anim_player.play(_GetAnimationName())

func UpdateAnimation() -> void:
	anim_player.play(_GetAnimationName())

func _GetAnimationName() -> String:
	match facing_dir:
		Direction.LEFT: return "walk_left"
		Direction.RIGHT: return "walk_right"
		Direction.UP: return "walk_up"
		Direction.DOWN: return "walk_down"
	return "Never happens!"
