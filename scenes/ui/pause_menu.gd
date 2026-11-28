extends Control

@export var main_menu: PackedScene

@onready var anim_player := $AnimationPlayer
@onready var audio_player := $AudioStreamPlayer

enum PauseState {
	NotPaused,
	Pause,
	Journal
}

func resume() -> void:
	get_tree().paused = false
	anim_player.play("resume")

func pause() -> void:
	get_tree().paused = true
	anim_player.play("pause")
	
func toggle_pause() -> void:
	if is_paused():
		resume()
	else:
		pause()
	
func is_paused() -> bool:
	return get_tree().paused

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	anim_player.play("RESET")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		toggle_pause()

func _on_resume_pressed() -> void:
	resume()

func _on_horse_pressed() -> void:
	audio_player.pitch_scale = 1 + (randf() - 0.5) * .5
	audio_player.play()
