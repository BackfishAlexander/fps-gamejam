@tool
class_name LevelLoader
extends Node3D

signal level_loaded(data: LevelData)

@export var level_data: LevelData: set = set_level_data
@export var preview_in_editor := true: set = _set_preview_in_editor

@export_tool_button("Reload Level", "Reload") var reload_button := reload
@export_tool_button("Clear Level", "Clear") var clear_button := clear


func _ready() -> void:
	if level_data == null:
		return
	if Engine.is_editor_hint() and not preview_in_editor:
		return
	reload()


func set_level_data(value: LevelData) -> void:
	if level_data != null and level_data.changed.is_connected(reload):
		level_data.changed.disconnect(reload)

	level_data = value

	if Engine.is_editor_hint() and level_data != null and not level_data.changed.is_connected(reload):
		level_data.changed.connect(reload)

	if not is_inside_tree():
		return
	if Engine.is_editor_hint() and not preview_in_editor:
		clear()
		return
	reload()


func load_level(data: LevelData) -> void:
	set_level_data(data)


func load_level_from_path(path: String) -> LevelData:
	var loaded := ResourceLoader.load(path) as LevelData
	if loaded != null:
		load_level(loaded)
	return loaded


func reload() -> void:
	if level_data == null or not level_data.is_valid():
		clear()
		return
	LevelBuilder.build_into(self, level_data)
	level_loaded.emit(level_data)


func clear() -> void:
	LevelBuilder.clear_from(self)


func get_spawn_position() -> Vector3:
	if level_data == null or not level_data.is_valid():
		return global_position
	return to_global(level_data.cell_to_local(level_data.spawn_cell))


func _set_preview_in_editor(value: bool) -> void:
	preview_in_editor = value
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	if preview_in_editor:
		reload()
	else:
		clear()
