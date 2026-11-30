@tool
class_name SpriteObject
extends Sprite3D

static var material_template: ShaderMaterial = preload("res://resources/sprite_object_material_default.material")

@onready var shadow_copier: Sprite3D = Sprite3D.new()
@onready var material: ShaderMaterial = material_template.duplicate()


var _shadow_enabled = true
@export var shadow_enabled: bool = true:
	set(value):
		_shadow_enabled = value
		if !shadow_copier: return
		shadow_copier.visible = value
	get: return _shadow_enabled
	
@export_category("Image Settings")

var _horizontal_frames := 1
@export var horizontal_frames: int = 1:
	set(value):
		_horizontal_frames = value
		hframes = value
		if !shadow_copier: return
		shadow_copier.hframes = value
	get: return _horizontal_frames

var _vertical_frames := 1
@export var vertical_frames: int = 1:
	set(value):
		_vertical_frames = value
		vframes = value
		if !shadow_copier: return
		shadow_copier.vframes = value
	get: return _vertical_frames


@export var sprite_texture: Texture2D:
	set(value):
		texture = value
		if !material: return
		material.set_shader_parameter("albedo_texture", value)
		shadow_copier.texture = texture
	get: return texture

var _alpha: float = 0.0
@export var alpha: float:
	set(value):
		_alpha = value
		if !material: return
		material.set_shader_parameter("fade_factor", value)
	get: return _alpha

@export_category("Fade Settings")
@export var fade_min: float = 50.0
@export var fade_max: float = 100.0
@export var fade_enabled: bool = false

@export_category("Outline Settings")
var _outline_enabled = false
@export var outline_enabled: bool = false:
	set(value):
		_outline_enabled = value
		if !material: return
		material.set_shader_parameter("outline_enabled", value)
	get: return _outline_enabled
	
var _outline_pixels: int = 5
@export var outline_pixels: int = 5:
	set(value):
		_outline_pixels = value
		if !material: return
		material.set_shader_parameter("outline_thickness", value)
	get: return _outline_pixels

var _outline_color := Color.WHITE
@export var outline_color: Color = Color.WHITE:
	set(value):
		_outline_color = value
		if !material: return
		material.set_shader_parameter("outline_color", value)
	get: return _outline_color

func _ready() -> void:	
	material.set_shader_parameter("outline_thickness", outline_pixels)
	material.set_shader_parameter("outline_enabled", outline_enabled)
	material.set_shader_parameter("albedo_texture", sprite_texture)
	material.set_shader_parameter("outline_color", outline_color)
	material.set_shader_parameter("fade_factor", alpha)
	
	if not Engine.is_editor_hint():
		add_child(shadow_copier)
		shadow_copier.owner = self
		
	shadow_copier.texture = texture
	shadow_copier.visible = shadow_enabled
	shadow_copier.hframes = hframes
	shadow_copier.vframes = vframes
	shadow_copier.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	shadow_copier.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	
	self.frame_changed.connect(_on_frame_changed)
	
	texture = sprite_texture
	material_override = material
	
func _process(delta: float) -> void:
	if true:
		return
		
	var camera := get_viewport().get_camera_3d() if not Engine.is_editor_hint() else EditorInterface.get_editor_viewport_3d(0).get_camera_3d()
	var dist = global_position.distance_to(camera.global_position)
	var normalized_dist = inverse_lerp(fade_min, fade_max, dist) if fade_enabled else 0
	material.set_shader_parameter("fade_factor", clamp(normalized_dist, 0.0, 1.0))

func _on_frame_changed() -> void:
	shadow_copier.frame = frame
