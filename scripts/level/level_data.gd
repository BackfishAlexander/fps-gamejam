@tool
class_name LevelData
extends Resource

enum Cell {
	VOID = 0,
	FLOOR = 1,
	WALL = 2,
}

@export var width := 0
@export var height := 0
@export var cells: PackedByteArray = PackedByteArray()
@export var cell_size := 3.0
@export var wall_height := 3.0
@export var generate_ceiling := true
@export var enclose_bounds := true
@export var center_origin := true
@export var variation_seed := 0
@export var spawn_cell := Vector2i.ZERO
@export var palette: LevelPalette


func is_valid() -> bool:
	return width > 0 and height > 0 and cells.size() == width * height


func is_in_bounds(x: int, y: int) -> bool:
	return x >= 0 and x < width and y >= 0 and y < height


func get_cell(x: int, y: int) -> int:
	if not is_in_bounds(x, y):
		return Cell.VOID
	return cells[y * width + x]


func set_cell(x: int, y: int, value: int) -> void:
	if not is_in_bounds(x, y):
		return
	cells[y * width + x] = value


func get_origin_offset() -> Vector3:
	if not center_origin:
		return Vector3.ZERO
	return Vector3(-width * cell_size * 0.5, 0.0, -height * cell_size * 0.5)


func cell_to_local(cell: Vector2i) -> Vector3:
	var offset := get_origin_offset()
	return Vector3(
		offset.x + (cell.x + 0.5) * cell_size,
		0.0,
		offset.z + (cell.y + 0.5) * cell_size
	)


func get_floor_cells() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if not is_valid():
		return result
	for y in height:
		for x in width:
			if cells[y * width + x] == Cell.FLOOR:
				result.append(Vector2i(x, y))
	return result
