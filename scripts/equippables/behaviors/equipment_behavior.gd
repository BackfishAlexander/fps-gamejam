class_name EquipmentBehavior
extends EquippableBehavior

var equipment_data: EquipmentData


func setup(item_data: EquippableData, initial_uses: int = -2) -> void:
	super.setup(item_data, initial_uses)
	equipment_data = item_data as EquipmentData


func get_cooldown(_ctx: EquippableContext) -> float:
	if equipment_data == null or equipment_data.use_cooldown <= 0.0:
		return 0.0
	return maxf(0.0, StatManager.get_stat(Stat.Id.EQUIPMENT_COOLDOWN, equipment_data.use_cooldown))
