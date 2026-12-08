@tool
class_name LevelGenerator
extends Node3D

signal level_generated(data: LevelData)
signal level_saved(path: String)

@export_group("Source")
@export var source_texture: Texture2D
@export_file("*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp") var source_file := ""
@export_range(0.0, 1.0, 0.01) var brightness_threshold := 0.5
@export var invert_pixels := false

@export_group("Geometry")
@export var palette: LevelPalette
@export var cell_size := 3.0
@export var wall_height := 3.0
@export var generate_ceiling := true
@export var enclose_bounds := true
@export var center_origin := true
@export var variation_seed := 0

@export_group("Output")
@export_custom(PROPERTY_HINT_SAVE_FILE, "*.tres,*.res") var save_path := "res://resources/levels/generated_level.tres"

@export_group("Tools")
@export_tool_button("Generate Preview", "MeshInstance3D") var generate_button := generate
@export_tool_button("Save Level Resource", "Save") var save_button := save_level
@export_tool_button("Clear Preview", "Clear") var clear_button := clear

var _generated_data: LevelData


func build_level_data() -> LevelData:
	var image := LevelImageParser.load_image(source_texture, source_file)
	if image == null:
		return null

	var data := LevelImageParser.parse(image, brightness_threshold, invert_pixels)
	if data == null:
		return null

	data.cell_size = maxf(cell_size, 0.1)
	data.wall_height = maxf(wall_height, 0.1)
	data.generate_ceiling = generate_ceiling
	data.enclose_bounds = enclose_bounds
	data.center_origin = center_origin
	data.variation_seed = variation_seed
	data.palette = palette
	return data


func generate() -> LevelData:
	var data := build_level_data()
	if data == null:
		push_warning("LevelGenerator: assign a source_texture or source_file before generating.")
		return null

	_generated_data = data
	LevelBuilder.build_into(self, data)
	level_generated.emit(data)
	return data


func save_level(path: String = "") -> Error:
	var target_path := save_path if path.is_empty() else path
	if target_path.is_empty():
		push_warning("LevelGenerator: save_path is empty.")
		return ERR_INVALID_PARAMETER

	var data := build_level_data()
	if data == null:
		push_warning("LevelGenerator: cannot save without a valid source image.")
		return ERR_INVALID_DATA

	_generated_data = data
	if is_inside_tree():
		LevelBuilder.build_into(self, data)

	var dir_path := ProjectSettings.globalize_path(target_path.get_base_dir())
	DirAccess.make_dir_recursive_absolute(dir_path)

	var err := ResourceSaver.save(data, target_path)
	if err != OK:
		push_error("LevelGenerator: failed to save level to %s (error %d)." % [target_path, err])
		return err

	data.take_over_path(target_path)
	if Engine.is_editor_hint() and Engine.has_singleton("EditorInterface"):
		var editor_fs: Variant = Engine.get_singleton("EditorInterface").call("get_resource_filesystem")
		if editor_fs != null:
			editor_fs.call("scan")

	level_saved.emit(target_path)
	return OK


func clear() -> void:
	_generated_data = null
	LevelBuilder.clear_from(self)


func get_generated_data() -> LevelData:
	return _generated_data
