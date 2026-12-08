@tool
class_name LevelPalette
extends Resource

@export var wall_textures: Array[Texture2D] = []
@export var floor_textures: Array[Texture2D] = []
@export var ceiling_textures: Array[Texture2D] = []
@export_range(0.0, 1.0, 0.01) var variant_chance := 0.25
@export var texture_filter: BaseMaterial3D.TextureFilter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
@export_range(0.0, 1.0, 0.01) var roughness := 0.9
@export var fallback_color := Color(0.35, 0.35, 0.38, 1.0)

var _rng := RandomNumberGenerator.new()


func pick_wall_texture(seed_value: int) -> Texture2D:
	return _pick_texture(wall_textures, seed_value)


func pick_floor_texture(seed_value: int) -> Texture2D:
	return _pick_texture(floor_textures, seed_value)


func pick_ceiling_texture(seed_value: int) -> Texture2D:
	return _pick_texture(ceiling_textures, seed_value)


func create_material(texture: Texture2D) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.roughness = roughness
	material.texture_filter = texture_filter
	if texture != null:
		material.albedo_texture = texture
	else:
		material.albedo_color = fallback_color
	return material


func _pick_texture(textures: Array[Texture2D], seed_value: int) -> Texture2D:
	if textures.is_empty():
		return null
	if textures.size() == 1:
		return textures[0]
	_rng.seed = seed_value
	if _rng.randf() >= variant_chance:
		return textures[0]
	return textures[_rng.randi_range(1, textures.size() - 1)]
