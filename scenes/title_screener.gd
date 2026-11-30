extends Control

@export var main_scene: PackedScene
@export var first_map: PackedScene

@onready var anim_player: AnimationPlayer = $Control/AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


var deb = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if deb: return
	if Input.is_anything_pressed():
		deb = true
		anim_player.play("land")
		await anim_player.animation_finished
		
		anim_player.play("fade")
		await anim_player.animation_finished
		
		SceneManager.load_backup_scene(main_scene)
		SceneManager.switch_scene(first_map)
