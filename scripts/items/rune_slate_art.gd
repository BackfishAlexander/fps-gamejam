@tool
class_name RuneSlateArt
extends RefCounted

const SHADER_2D: Shader = preload("res://shaders/rune_slate_2d.gdshader")
const SHADER_3D: Shader = preload("res://shaders/rune_slate_3d.gdshader")
const SLATE_TEXTURE: Texture2D = preload("res://textures/items/rune_slate.png")
const DEFAULT_WORLD_SIZE: float = 1.05

static func apply_to_sprite3d(sprite: Sprite3D, item: ItemResource, world_size: float = DEFAULT_WORLD_SIZE) -> void:
	if sprite == null or item == null:
		return
	var tex: Texture2D = item.item_sprite as Texture2D
	sprite.texture = tex
	if tex != null:
		var max_dim: float = maxf(tex.get_size().x, tex.get_size().y)
		if max_dim > 0.0:
			sprite.pixel_size = world_size / max_dim

	if item.use_rune_slate:
		sprite.material_override = _make_material(SHADER_3D, item)
	else:
		sprite.material_override = null
		sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y

static func apply_to_texture_rect(rect: TextureRect, item: ItemResource) -> void:
	if rect == null or item == null:
		return
	rect.texture = item.item_sprite as Texture2D
	rect.material = _make_material(SHADER_2D, item) if item.use_rune_slate else null

static func _make_material(shader: Shader, item: ItemResource) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("slate_texture", SLATE_TEXTURE)
	if item.item_sprite != null:
		mat.set_shader_parameter("rune_icon", item.item_sprite)
	mat.set_shader_parameter("rune_color", item.rune_color)
	mat.set_shader_parameter("phase_offset", randf() * TAU)
	return mat
