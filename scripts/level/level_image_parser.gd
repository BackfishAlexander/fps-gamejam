class_name LevelImageParser
extends RefCounted


static func load_image(texture: Texture2D, file_path: String) -> Image:
	if texture != null:
		return texture.get_image()
	if file_path.is_empty():
		return null
	if file_path.begins_with("res://") and ResourceLoader.exists(file_path):
		var resource := ResourceLoader.load(file_path)
		if resource is Texture2D:
			return resource.get_image()
		if resource is Image:
			return resource
	return Image.load_from_file(ProjectSettings.globalize_path(file_path))


static func parse(image: Image, brightness_threshold := 0.5, invert_pixels := false) -> LevelData:
	if image == null or image.is_empty():
		return null
	var source := image
	if source.is_compressed():
		source = image.duplicate() as Image
		source.decompress()

	var data := LevelData.new()
	data.width = source.get_width()
	data.height = source.get_height()
	data.cells.resize(data.width * data.height)

	for y in data.height:
		for x in data.width:
			var pixel := source.get_pixel(x, y)
			var cell := LevelData.Cell.VOID
			if pixel.a >= 0.5:
				var is_bright := pixel.get_luminance() >= brightness_threshold
				var is_floor := not is_bright if invert_pixels else is_bright
				cell = LevelData.Cell.FLOOR if is_floor else LevelData.Cell.WALL
			data.cells[y * data.width + x] = cell

	data.spawn_cell = _find_spawn_cell(data)
	return data


static func _find_spawn_cell(data: LevelData) -> Vector2i:
	var center := Vector2(data.width * 0.5, data.height * 0.5)
	var best := Vector2i.ZERO
	var best_dist := INF
	for y in data.height:
		for x in data.width:
			if data.get_cell(x, y) != LevelData.Cell.FLOOR:
				continue
			var dist := Vector2(x + 0.5, y + 0.5).distance_squared_to(center)
			if dist < best_dist:
				best_dist = dist
				best = Vector2i(x, y)
	return best
