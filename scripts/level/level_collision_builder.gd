class_name LevelCollisionBuilder
extends RefCounted

const SLAB_THICKNESS := 0.5
const CARDINAL_OFFSETS := [
	Vector2i(0, -1),
	Vector2i(0, 1),
	Vector2i(-1, 0),
	Vector2i(1, 0),
]


static func populate_body(body: StaticBody3D, data: LevelData) -> void:
	if body == null or data == null or not data.is_valid():
		return

	var offset := data.get_origin_offset()
	var s := data.cell_size
	var h := data.wall_height

	var floor_mask := PackedByteArray()
	floor_mask.resize(data.width * data.height)
	for i in data.cells.size():
		if data.cells[i] == LevelData.Cell.FLOOR:
			floor_mask[i] = 1

	var floor_rects := _merge_rects(floor_mask, data.width, data.height)
	for rect in floor_rects:
		_add_box(body, rect, offset, s, -SLAB_THICKNESS * 0.5, SLAB_THICKNESS)
		if data.generate_ceiling:
			_add_box(body, rect, offset, s, h + SLAB_THICKNESS * 0.5, SLAB_THICKNESS)

	var pad_w := data.width + 2
	var pad_h := data.height + 2
	var wall_mask := PackedByteArray()
	wall_mask.resize(pad_w * pad_h)

	for y in data.height:
		for x in data.width:
			if data.get_cell(x, y) != LevelData.Cell.FLOOR:
				continue
			for dir: Vector2i in CARDINAL_OFFSETS:
				var nx := x + dir.x
				var ny := y + dir.y
				if _needs_wall(data, nx, ny):
					wall_mask[(ny + 1) * pad_w + (nx + 1)] = 1

	var wall_rects := _merge_rects(wall_mask, pad_w, pad_h)
	for rect in wall_rects:
		var shifted := Rect2i(rect.position - Vector2i.ONE, rect.size)
		_add_box(body, shifted, offset, s, h * 0.5, h)


static func _needs_wall(data: LevelData, x: int, y: int) -> bool:
	var cell := data.get_cell(x, y)
	if cell == LevelData.Cell.WALL:
		return true
	return data.enclose_bounds and cell == LevelData.Cell.VOID


static func _merge_rects(mask: PackedByteArray, width: int, height: int) -> Array[Rect2i]:
	var visited := PackedByteArray()
	visited.resize(mask.size())
	var rects: Array[Rect2i] = []

	for y in height:
		for x in width:
			var idx := y * width + x
			if mask[idx] == 0 or visited[idx] != 0:
				continue

			var w := 1
			while x + w < width:
				var next_idx := y * width + x + w
				if mask[next_idx] == 0 or visited[next_idx] != 0:
					break
				w += 1

			var h := 1
			while y + h < height:
				var row_full := true
				for dx in w:
					var check_idx := (y + h) * width + x + dx
					if mask[check_idx] == 0 or visited[check_idx] != 0:
						row_full = false
						break
				if not row_full:
					break
				h += 1

			for dy in h:
				for dx in w:
					visited[(y + dy) * width + x + dx] = 1

			rects.append(Rect2i(x, y, w, h))

	return rects


static func _add_box(
	body: StaticBody3D,
	rect: Rect2i,
	offset: Vector3,
	cell_size: float,
	center_y: float,
	height: float
) -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(rect.size.x * cell_size, height, rect.size.y * cell_size)

	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(
		offset.x + (rect.position.x + rect.size.x * 0.5) * cell_size,
		center_y,
		offset.z + (rect.position.y + rect.size.y * 0.5) * cell_size
	)
	body.add_child(collider)
