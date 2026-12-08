class_name LevelMeshBuilder
extends RefCounted

const FACE_FLOOR := 0
const FACE_CEILING := 1
const FACE_NORTH := 2
const FACE_SOUTH := 3
const FACE_WEST := 4
const FACE_EAST := 5


static func build_mesh(data: LevelData) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if data == null or not data.is_valid():
		return mesh

	var palette := data.palette if data.palette != null else LevelPalette.new()
	var surfaces := {}
	var offset := data.get_origin_offset()
	var s := data.cell_size
	var h := data.wall_height

	for y in data.height:
		for x in data.width:
			if data.get_cell(x, y) != LevelData.Cell.FLOOR:
				continue

			var x0 := offset.x + x * s
			var x1 := x0 + s
			var z0 := offset.z + y * s
			var z1 := z0 + s

			var floor_tex := palette.pick_floor_texture(_cell_hash(x, y, FACE_FLOOR, data.variation_seed))
			_add_quad(
				surfaces,
				floor_tex,
				Vector3(x0, 0.0, z0),
				Vector3(x1, 0.0, z0),
				Vector3(x1, 0.0, z1),
				Vector3(x0, 0.0, z1),
				Vector3.UP
			)

			if data.generate_ceiling:
				var ceil_tex := palette.pick_ceiling_texture(_cell_hash(x, y, FACE_CEILING, data.variation_seed))
				_add_quad(
					surfaces,
					ceil_tex,
					Vector3(x0, h, z1),
					Vector3(x1, h, z1),
					Vector3(x1, h, z0),
					Vector3(x0, h, z0),
					Vector3.DOWN
				)

			if _needs_wall(data, x, y - 1):
				var north_tex := palette.pick_wall_texture(_cell_hash(x, y, FACE_NORTH, data.variation_seed))
				_add_quad(
					surfaces,
					north_tex,
					Vector3(x0, h, z0),
					Vector3(x1, h, z0),
					Vector3(x1, 0.0, z0),
					Vector3(x0, 0.0, z0),
					Vector3.BACK
				)

			if _needs_wall(data, x, y + 1):
				var south_tex := palette.pick_wall_texture(_cell_hash(x, y, FACE_SOUTH, data.variation_seed))
				_add_quad(
					surfaces,
					south_tex,
					Vector3(x1, h, z1),
					Vector3(x0, h, z1),
					Vector3(x0, 0.0, z1),
					Vector3(x1, 0.0, z1),
					Vector3.FORWARD
				)

			if _needs_wall(data, x - 1, y):
				var west_tex := palette.pick_wall_texture(_cell_hash(x, y, FACE_WEST, data.variation_seed))
				_add_quad(
					surfaces,
					west_tex,
					Vector3(x0, h, z1),
					Vector3(x0, h, z0),
					Vector3(x0, 0.0, z0),
					Vector3(x0, 0.0, z1),
					Vector3.RIGHT
				)

			if _needs_wall(data, x + 1, y):
				var east_tex := palette.pick_wall_texture(_cell_hash(x, y, FACE_EAST, data.variation_seed))
				_add_quad(
					surfaces,
					east_tex,
					Vector3(x1, h, z0),
					Vector3(x1, h, z1),
					Vector3(x1, 0.0, z1),
					Vector3(x1, 0.0, z0),
					Vector3.LEFT
				)

	for texture in surfaces:
		var st: SurfaceTool = surfaces[texture].st
		st.set_material(palette.create_material(texture))
		st.commit(mesh)

	return mesh


static func _needs_wall(data: LevelData, x: int, y: int) -> bool:
	var cell := data.get_cell(x, y)
	if cell == LevelData.Cell.WALL:
		return true
	return data.enclose_bounds and cell == LevelData.Cell.VOID


static func _add_quad(
	surfaces: Dictionary,
	texture: Texture2D,
	tl: Vector3,
	tr: Vector3,
	br: Vector3,
	bl: Vector3,
	normal: Vector3
) -> void:
	if not surfaces.has(texture):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		surfaces[texture] = { "st": st, "count": 0 }

	var entry: Dictionary = surfaces[texture]
	var st: SurfaceTool = entry.st
	var base: int = entry.count

	st.set_normal(normal)
	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(tl)
	st.set_uv(Vector2(1.0, 0.0))
	st.add_vertex(tr)
	st.set_uv(Vector2(1.0, 1.0))
	st.add_vertex(br)
	st.set_uv(Vector2(0.0, 1.0))
	st.add_vertex(bl)

	st.add_index(base)
	st.add_index(base + 1)
	st.add_index(base + 2)
	st.add_index(base)
	st.add_index(base + 2)
	st.add_index(base + 3)

	entry.count = base + 4


static func _cell_hash(x: int, y: int, face: int, seed_value: int) -> int:
	return hash([x, y, face, seed_value])
