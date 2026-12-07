class_name EquipmentData
extends EquippableData

@export_group("Equipment Stats")
@export var use_cooldown := 0.0


func create_default_behavior() -> EquippableBehavior:
	return EquipmentBehavior.new()
