extends ItemNode

func _apply_effect() -> void:
	ProjectileManager.add_modifier(Scenes.MODIFIER_PIERCE_RICOCHET.instantiate())
