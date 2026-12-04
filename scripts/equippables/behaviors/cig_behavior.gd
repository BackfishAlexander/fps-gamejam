class_name CigBehavior
extends EquippableBehavior


func on_equip(_ctx: EquippableContext) -> void:
	pass


func on_use(_ctx: EquippableContext) -> void:
	pass


func on_action_frame(_ctx: EquippableContext) -> void:
	pass


func on_use_finished(ctx: EquippableContext) -> void:
	super.on_use_finished(ctx)


func on_tick(_ctx: EquippableContext, _delta: float) -> void:
	pass
