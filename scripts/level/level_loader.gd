@tool
class_name LevelLoader
extends Node3D

signal level_loaded(data: LevelData)

@export var level_data: LevelData: set = set_level_data
@export var preview_in_editor := true: set = _set_preview_in_editor

@export_group("Enemies")
@export var spawn_enemies := false
@export var enemy_scene: PackedScene = preload("res://scenes/enemies/goblin.tscn")
@export_range(0.0, 10.0, 0.05) var enemy_density := 0.15
@export var safezones: Array[Node3D] = []
@export var safezone_radii: Array[float] = []
@export var default_safezone_radius := 8.0

@export_tool_button("Reload Level", "Reload") var reload_button := reload
@export_tool_button("Clear Level", "Clear") var clear_button := clear

var _enemies_spawned := false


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
	_enemies_spawned = false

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
	if not Engine.is_editor_hint() and spawn_enemies and not _enemies_spawned:
		_enemies_spawned = true
		call_deferred("_spawn_enemies")
	level_loaded.emit(level_data)


func clear() -> void:
	LevelBuilder.clear_from(self)


func get_spawn_position() -> Vector3:
	if level_data == null or not level_data.is_valid():
		return global_position
	return to_global(level_data.cell_to_local(level_data.spawn_cell))


func _spawn_enemies() -> void:
	if Engine.is_editor_hint() or not spawn_enemies or enemy_scene == null or enemy_density <= 0.0:
		return
	if level_data == null or not level_data.is_valid():
		return
	var enemy_manager: Node = get_node_or_null("/root/EnemyManager")
	if enemy_manager == null:
		return

	var sz_positions: Array[Vector3] = []
	var sz_radii_sq: Array[float] = []
	for i in safezones.size():
		var zone: Node3D = safezones[i]
		if zone == null:
			continue
		var r: float = safezone_radii[i] if i < safezone_radii.size() else default_safezone_radius
		if r <= 0.0:
			continue
		sz_positions.append(zone.global_position)
		sz_radii_sq.append(r * r)

	var whole := int(floor(enemy_density))
	var frac := enemy_density - float(whole)
	var jitter := level_data.cell_size * 0.35

	for cell in level_data.get_floor_cells():
		var count := whole + (1 if randf() < frac else 0)
		if count <= 0:
			continue
		var center := to_global(level_data.cell_to_local(cell))
		for _n in count:
			var pos := center + Vector3(randf_range(-jitter, jitter), 0.0, randf_range(-jitter, jitter))
			if not _is_in_safezone(pos, sz_positions, sz_radii_sq):
				enemy_manager.call("spawn", enemy_scene, pos)


func _is_in_safezone(pos: Vector3, positions: Array[Vector3], radii_sq: Array[float]) -> bool:
	for i in positions.size():
		var dx := pos.x - positions[i].x
		var dz := pos.z - positions[i].z
		if dx * dx + dz * dz <= radii_sq[i]:
			return true
	return false


func _set_preview_in_editor(value: bool) -> void:
	preview_in_editor = value
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	if preview_in_editor:
		reload()
	else:
		clear()
