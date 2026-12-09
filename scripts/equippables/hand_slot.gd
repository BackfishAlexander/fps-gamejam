class_name HandSlot
extends Node

enum Side { LEFT, RIGHT }

signal item_changed(side: int, data: EquippableData)
signal item_used(side: int, data: EquippableData)

var side: int = Side.RIGHT
var data: EquippableData
var behavior: EquippableBehavior
var view: HandView

var _empty_data: EquippableData
var _player: CharacterBody3D
var _camera: Camera3D
var _sfx_player: AudioStreamPlayer
var _playing_use := false


func initialize(
	slot_side: int,
	owner_player: CharacterBody3D,
	owner_camera: Camera3D,
	hand_view: HandView,
	empty_hand_data: EquippableData
) -> void:
	side = slot_side
	_player = owner_player
	_camera = owner_camera
	view = hand_view
	_empty_data = empty_hand_data
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.bus = "Soundeffects"
	add_child(_sfx_player)
	if view != null:
		view.action_frame_reached.connect(_on_action_frame)
		view.animation_finished.connect(_on_animation_finished)
	_play_idle()


func is_empty() -> bool:
	return data == null


func get_uses_left() -> int:
	return behavior.uses_left if behavior != null else -1


func can_hold_use() -> bool:
	return data != null and data.can_hold_use


func equip(new_data: EquippableData, existing_uses: int = -2) -> void:
	if new_data == null:
		clear()
		return
	if behavior != null:
		behavior.on_unequip(_make_context())
	data = new_data
	behavior = _instantiate_behavior(new_data)
	behavior.setup(new_data, existing_uses)
	_playing_use = false
	behavior.on_equip(_make_context())
	_play_sfx(data.equip_sfx)
	if data.equip_anim != null and view != null:
		view.play(data.equip_anim, false)
	else:
		_play_idle()
	item_changed.emit(side, data)


func clear() -> void:
	if behavior != null:
		behavior.on_unequip(_make_context())
	data = null
	behavior = null
	_playing_use = false
	_play_idle()
	item_changed.emit(side, null)


func detach_for_drop() -> Dictionary:
	if data == null:
		return {}
	var dropped_data := data
	var dropped_behavior := behavior
	var dropped_uses := behavior.uses_left if behavior != null else -1
	var ctx := _make_context()
	if dropped_behavior != null:
		dropped_behavior.on_unequip(ctx)
	_play_sfx(dropped_data.drop_sfx)
	data = null
	behavior = null
	_playing_use = false
	_play_idle()
	item_changed.emit(side, null)
	return {
		"data": dropped_data,
		"uses": dropped_uses,
		"behavior": dropped_behavior,
		"context": ctx,
	}


func try_use() -> bool:
	if data == null or behavior == null:
		return false
	var ctx := _make_context()
	if not behavior.use(ctx):
		return false
	_play_sfx(data.use_sfx)
	item_used.emit(side, data)
	if data.use_anim != null and view != null:
		_playing_use = true
		view.play(data.use_anim, false, behavior.get_use_anim_speed_scale(ctx))
	else:
		behavior.on_action_frame(ctx)
		behavior.on_use_finished(ctx)
		_check_consume()
	return true


func try_alt_use() -> bool:
	if data == null or behavior == null:
		return false
	var ctx := _make_context()
	if not behavior.alt_use(ctx):
		return false
	if data.alt_use_anim != null and view != null:
		_playing_use = false
		view.play(data.alt_use_anim, false)
	return true


func tick(delta: float) -> void:
	if behavior != null:
		behavior.tick(_make_context(), delta)


func _on_action_frame(_anim: SpriteSheetAnim) -> void:
	if _playing_use and behavior != null:
		behavior.on_action_frame(_make_context())


func _on_animation_finished(_anim: SpriteSheetAnim) -> void:
	var was_using := _playing_use
	_playing_use = false
	if was_using and behavior != null:
		behavior.on_use_finished(_make_context())
		if _check_consume():
			return
	_play_idle()


func _check_consume() -> bool:
	if data != null and data.consume_on_empty and behavior != null and behavior.uses_left == 0:
		clear()
		return true
	return false


func _play_idle() -> void:
	if view == null:
		return
	var source := data if data != null else _empty_data
	if source != null and source.idle_anim != null:
		view.play(source.idle_anim, true)


func _play_sfx(stream: AudioStream) -> void:
	if stream != null and _sfx_player != null:
		_sfx_player.pitch_scale = randf_range(1 - data.random_pitch_offset, 1 + data.random_pitch_offset)
		_sfx_player.stream = stream
		_sfx_player.play()


func _instantiate_behavior(item_data: EquippableData) -> EquippableBehavior:
	if item_data.behavior_script != null:
		var inst = item_data.behavior_script.new()
		if inst is EquippableBehavior:
			return inst
	return item_data.create_default_behavior()


func _make_context() -> EquippableContext:
	var ctx := EquippableContext.new()
	ctx.player = _player
	ctx.camera = _camera
	ctx.hand_slot = self
	ctx.side = side
	ctx.world = _player.get_parent() as Node3D if _player != null else null
	return ctx
