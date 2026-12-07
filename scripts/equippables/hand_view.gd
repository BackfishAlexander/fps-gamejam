class_name HandView
extends TextureRect

signal action_frame_reached(anim: SpriteSheetAnim)
signal animation_finished(anim: SpriteSheetAnim)

@export var time_offset := 0.0

var current_anim: SpriteSheetAnim

var _atlas := AtlasTexture.new()
var _time := 0.0
var _speed_scale := 1.0
var _last_frame := -1
var _action_fired := false


func _ready() -> void:
	texture = _atlas


func _process(delta: float) -> void:
	if current_anim == null or current_anim.texture == null or current_anim.frame_count <= 0:
		return
	_time += delta * _speed_scale
	var raw_idx := int(_time * current_anim.fps)
	var idx := raw_idx
	if current_anim.loop:
		idx = posmod(raw_idx, current_anim.frame_count)
	elif raw_idx >= current_anim.frame_count:
		if not _action_fired and current_anim.action_trigger_frame < current_anim.frame_count:
			_action_fired = true
			action_frame_reached.emit(current_anim)
		var finished_anim := current_anim
		current_anim = null
		animation_finished.emit(finished_anim)
		return
	if not _action_fired and not current_anim.loop and idx >= current_anim.action_trigger_frame:
		_action_fired = true
		action_frame_reached.emit(current_anim)
	if idx != _last_frame:
		_last_frame = idx
		_atlas.region = current_anim.get_frame_region(idx)


func play(anim: SpriteSheetAnim, apply_offset: bool = false, speed_scale: float = 1.0) -> void:
	current_anim = anim
	_last_frame = -1
	_action_fired = false
	_speed_scale = maxf(0.01, speed_scale)
	if anim == null or anim.texture == null:
		_atlas.atlas = null
		return
	_atlas.atlas = anim.texture
	_time = time_offset if apply_offset else 0.0
	var start_idx := posmod(int(_time * anim.fps), maxi(1, anim.frame_count)) if anim.loop else 0
	_last_frame = start_idx
	_atlas.region = anim.get_frame_region(start_idx)
	update_minimum_size()
