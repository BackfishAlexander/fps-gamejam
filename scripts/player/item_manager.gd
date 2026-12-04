class_name ItemManager
extends Node3D

func add_item(item: ItemResource) -> void:
	if item.item_node:
		_add_item_node(item.item_node.instantiate())
	
	if item.stat_id != Stat.Id.NONE:
		_add_stat_boost(
			item.stat_id,
			item.stat_amount,
			item.stat_is_multiplier
		)

func _add_item_node(item_node: Node3D) -> void:
	if item_node is not ItemNode:
		assert(false, "%s must extend from ItemNode." % item_node.name)
		item_node.queue_free()
		return
	
	add_child(item_node)

func _add_stat_boost(stat_id: Stat.Id, stat_amount: float, is_multiplier: bool = false) -> void:
	if is_multiplier:
		StatManager.add_multiplier(stat_id, stat_amount)
	
	else:
		StatManager.add_flat_bonus(stat_id, stat_amount)
