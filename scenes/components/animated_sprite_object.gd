@tool
class_name AnimatedSpriteObject
extends SpriteObject

@export var animation_player: AnimationPlayer

func _ready() -> void:
	if not Engine.is_editor_hint():
		animation_player.play(animation_player.name)
	super()
