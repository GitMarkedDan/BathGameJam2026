class_name Journal
extends Control

@onready var journal: TextureRect = $CenterContainer/Journal
@onready var textbox: TextEdit = $CenterContainer/Journal/Textbox

@onready var active_entry: BeastData = null

func load_data(data: BeastData):
	textbox.text = Beastiary.logs[data]
	journal.texture = data.journal_image
	active_entry = data

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	textbox.text_changed.connect(func():
		Beastiary.update_desc(active_entry, textbox.text)
	)
