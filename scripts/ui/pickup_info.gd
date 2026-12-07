class_name PickupInfo
extends CanvasLayer

signal queue_item_added

static var instance: PickupInfo

var pickup_info_display: PackedScene = preload("res://scenes/ui/pickup_info_display.tscn")
var _queue: Array[ItemResource] = []

var _displaying: bool = false

func _ready() -> void:
	instance = self
	queue_item_added.connect(_show_first_in_queue)

func _show_first_in_queue() -> void:
	if len(_queue) < 1 || _displaying: return
	_displaying = true
	
	var item = _queue[0]
	var display_instance: PickupInfoDisplay = pickup_info_display.instantiate()
	display_instance.item_resource = item
	
	display_instance.finished.connect(func(): 
		_displaying = false
		_show_first_in_queue()
	)
	
	_queue.pop_at(0)
	
	add_child(display_instance)
	

func add_item_to_queue(item_resource: ItemResource) -> void:
	_queue.append(item_resource)
	queue_item_added.emit()
