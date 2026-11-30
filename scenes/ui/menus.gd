extends Control

@export_file_path("*.tscn") var main_menu_path: String

enum PauseState {
	NotPaused,
	Paused,
	Journal
}

@onready var state := PauseState.NotPaused
@onready var main_menu: PackedScene = load(main_menu_path)
@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var pause_node: Control = $Pause
@onready var journal: Journal = $Journal


@onready var resume_button: TextureButton = $Pause/TextureRect/Resume

func resume() -> void:
	get_tree().paused = false
	match state:
		PauseState.NotPaused:
			pass
		PauseState.Paused:
			pause_node.visible = false
		PauseState.Journal:
			journal.visible = false
	visible = false
		
func pause() -> void:
	get_tree().paused = true
	state = PauseState.Paused
	visible = true
	pause_node.visible = true

func open_journal() -> void:
	if !journal.can_open():
		return
		
	get_tree().paused = true
	state = PauseState.Journal
	visible = true
	journal.visible = true
	journal.load_data_from_page(0)
	
func toggle_pause() -> void:
	if is_paused():
		resume()
	else:
		pause()

func toggle_journal() -> void:
	if is_paused():
		resume()
	else:
		open_journal()
	
func is_paused() -> bool:
	return get_tree().paused

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	resume()
	resume_button.pressed.connect(_on_resume_pressed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		toggle_pause()
		
	if Input.is_action_just_pressed("journal"):
		toggle_journal()

func _on_resume_pressed() -> void:
	resume()

func _on_horse_pressed() -> void:
	audio_player.pitch_scale = randf_range(0.8, 1.2)
	audio_player.play()

func _on_quit_pressed() -> void:
	SceneManager.exit_into_scene(main_menu)

func _on_journal_pressed() -> void:
	if !journal.can_open():
		toggle_journal()
		toggle_journal()
