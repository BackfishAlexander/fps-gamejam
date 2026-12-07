class_name SpriteSheetAnim
extends Resource

@export var texture: Texture2D
@export var frame_size := Vector2i(160, 180)
@export var columns := 0
@export var frame_count := 1
@export var fps := 15.0
@export var loop := true
@export var action_trigger_frame := 0


func get_columns() -> int:
	if columns > 0:
		return columns
	if texture != null and frame_size.x > 0:
		@warning_ignore("integer_division")
		return maxi(1, int(texture.get_width()) / frame_size.x)
	return 1


func get_frame_region(frame_index: int) -> Rect2:
	var cols := get_columns()
	var safe_idx := clampi(frame_index, 0, maxi(0, frame_count - 1))
	@warning_ignore("integer_division")
	var row := safe_idx / cols
	var col := safe_idx % cols
	return Rect2(col * frame_size.x, row * frame_size.y, frame_size.x, frame_size.y)


func get_duration() -> float:
	if fps <= 0.0 or frame_count <= 0:
		return 0.0
	return float(frame_count) / fps
