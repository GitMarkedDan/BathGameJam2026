@tool
class_name StaticFrameCreature
extends Beast

@export var frame: int = 0:
	set(value): sprite.frame = value
	get: return sprite.frame
