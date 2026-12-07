class_name ItemManager
extends Node3D

class NodeStack:
	var item_node: ItemNode
	var amount: int

var _stack_count: Dictionary[String, NodeStack]

func add_item(item: ItemResource) -> void:
	if item.item_node:
		_add_item_node(item)
	
	if !item.stat_upgrades.is_empty():
		_add_stat_boosts(item)
		

func _add_item_node(item_resource: ItemResource) -> void:
	var item_node: ItemNode = item_resource.item_node.instantiate()
	
	if item_node is not ItemNode:
		assert(false, "%s must extend from ItemNode." % item_node.name)
		item_node.queue_free()
		return
	
	var item_name = item_resource.item_name
	if item_name in _stack_count.keys():
		var new_amount = _stack_count[item_name].amount + 1
		_stack_count[item_name].amount = new_amount
		_stack_count[item_name].item_node.stack_count = new_amount
		_stack_count[item_name].item_node._apply_effect()
	
	else:
		add_child(item_node)
		
		var stack = NodeStack.new()
		stack.item_node = item_node
		stack.amount = 1
		_stack_count[item_name] = stack

func _add_stat_boosts(item: ItemResource) -> void:
	for stat: StatUpgrade in item.stat_upgrades:
		if stat.is_multiplier:
			StatManager.add_multiplier(stat.stat_id, stat.amount)
		
		else:
			StatManager.add_flat_bonus(stat.stat_id, stat.amount)
