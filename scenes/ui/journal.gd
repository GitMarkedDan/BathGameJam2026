class_name Journal
extends Control

@onready var journal: TextureRect = $Journal
@onready var textbox: TextEdit = $Journal/Textbox
@onready var left_button: BaseButton = $left
@onready var right_button: BaseButton = $right

@onready var active_entry: BeastData = null
@onready var active_page: int = 0

func _load_data(data: BeastData):
	textbox.text = Beastiary.logs[data]
	journal.texture = data.journal_image
	active_entry = data
	
func load_data_from_page(page_num: int):
	var keys := Beastiary.discovered.keys()
	_load_data(keys[page_num])
	active_page = page_num
	right_button.visible = keys.size() != page_num + 1
	left_button.visible = page_num != 0

func can_open() -> bool:
	return Beastiary.discovered.keys().size() != 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	textbox.text_changed.connect(func():
		Beastiary.update_desc(active_entry, textbox.text)
	)

func _on_right_pressed() -> void:
	load_data_from_page(active_page + 1)

func _on_left_pressed() -> void:
	load_data_from_page(active_page - 1)
