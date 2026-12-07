class_name EquippableBehavior
extends RefCounted

var data: EquippableData
var uses_left := -1
var cooldown_remaining := 0.0
var is_using := false


func setup(item_data: EquippableData, initial_uses: int = -2) -> void:
	data = item_data
	if initial_uses == -2:
		uses_left = item_data.max_uses if item_data != null else -1
	else:
		uses_left = initial_uses


func get_cooldown(_ctx: EquippableContext) -> float:
	return 0.0


func get_use_anim_speed_scale(_ctx: EquippableContext) -> float:
	return 1.0


func can_use(_ctx: EquippableContext) -> bool:
	if data == null or is_using or cooldown_remaining > 0.0:
		return false
	if uses_left == 0:
		return false
	return true


func use(ctx: EquippableContext) -> bool:
	if not can_use(ctx):
		return false
	if uses_left > 0:
		uses_left -= 1
	cooldown_remaining = get_cooldown(ctx)
	is_using = data.use_anim != null
	on_use(ctx)
	return true


func alt_use(ctx: EquippableContext) -> bool:
	if data == null or is_using:
		return false
	on_alt_use(ctx)
	return true


func tick(ctx: EquippableContext, delta: float) -> void:
	if cooldown_remaining > 0.0:
		cooldown_remaining = maxf(0.0, cooldown_remaining - delta)
	on_tick(ctx, delta)


func on_equip(_ctx: EquippableContext) -> void:
	pass


func on_unequip(_ctx: EquippableContext) -> void:
	pass


func on_drop(_ctx: EquippableContext, _pickup: Node3D) -> void:
	pass


func on_use(_ctx: EquippableContext) -> void:
	pass


func on_alt_use(_ctx: EquippableContext) -> void:
	pass


func on_action_frame(_ctx: EquippableContext) -> void:
	pass


func on_use_finished(ctx: EquippableContext) -> void:
	is_using = false
	if uses_left == 0:
		on_depleted(ctx)


func on_depleted(_ctx: EquippableContext) -> void:
	pass


func on_tick(_ctx: EquippableContext, _delta: float) -> void:
	pass
